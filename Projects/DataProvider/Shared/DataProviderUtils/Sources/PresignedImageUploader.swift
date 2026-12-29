import Foundation

import Network

/// 상품 하나 또는 그룹 사진 한 묶음을 선택 순서대로 업로드한다.
public struct PresignedImageUploader: Sendable {

    public enum Purpose: String, Encodable, Sendable {

        case vote = "SHOULD_I_BUY"
        case chat = "CHAT"
    }

    private struct File: Encodable {

        let contentType = "image/jpeg"
        let size: Int
    }

    private struct Request: Encodable {

        let purpose: Purpose
        let files: [File]
    }

    private struct Target: Decodable {

        let uploadUrl: URL
        let imageUrl: URL
    }

    private let client: APIClient

    public init(client: APIClient) {
        self.client = client
    }

    public func upload(_ photos: [Data], purpose: Purpose) async throws -> [URL] {
        guard !photos.isEmpty else { return [] }
        guard photos.count <= 3, photos.allSatisfy({ (1 ... 10_485_760).contains($0.count) }) else {
            throw NetworkError.invalidRequest
        }
        let files = photos.map { File(size: $0.count) }
        let endpoint = Endpoint<[Target]>(
            path: "/api/v1/images/presigned-urls", method: .post,
            body: Request(purpose: purpose, files: files)
        )
        let targets = try await client.send(endpoint)
        guard targets.count == photos.count, targets.allSatisfy({
            $0.uploadUrl.scheme == "https" && $0.uploadUrl.host != nil &&
                ["https", "http"].contains($0.imageUrl.scheme ?? "") && $0.imageUrl.host != nil &&
                $0.imageUrl.absoluteString.count <= 500
        }) else { throw URLError(.badServerResponse) }

        // 서명된 저장소 요청에는 앱의 인증 헤더를 보내지 않는다.
        for index in photos.indices {
            try Task.checkCancellation()
            var request = URLRequest(url: targets[index].uploadUrl)
            request.httpMethod = "PUT"
            request.setValue(files[index].contentType, forHTTPHeaderField: "Content-Type")
            request.setValue(String(files[index].size), forHTTPHeaderField: "Content-Length")
            let (_, response) = try await URLSession.shared.upload(for: request, from: photos[index])
            guard let http = response as? HTTPURLResponse, (200 ..< 300).contains(http.statusCode) else {
                throw URLError(.badServerResponse)
            }
        }
        return targets.map(\.imageUrl)
    }
}
