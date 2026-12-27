import Foundation

import Network

// MARK: - GroupPhotoUploader

/// 선택한 JPEG 축소본 한 장을 서명된 주소로 올린다.
struct GroupPhotoUploader {

    /// 앱 인증은 업로드 주소를 발급받을 때만 사용한다.
    let client: APIClient

    /// 서명에 사용한 형식과 바이트 수를 그대로 보내고 공개 주소만 반환한다.
    func upload(_ photo: Data) async throws -> String {
        let file = ImageFile(size: photo.count)
        let endpoint = Endpoint<[UploadTarget]>(
            path: "/api/v1/images/presigned-urls",
            method: .post,
            body: UploadRequest(files: [file])
        )
        let targets = try await client.send(endpoint)
        guard targets.count == 1, let target = targets.first, target.uploadUrl.scheme == "https" else {
            throw URLError(.badServerResponse)
        }

        var request = URLRequest(url: target.uploadUrl)
        request.httpMethod = "PUT"
        request.setValue(file.contentType, forHTTPHeaderField: "Content-Type")
        request.setValue(String(file.size), forHTTPHeaderField: "Content-Length")
        let (_, response) = try await URLSession.shared.upload(for: request, from: photo)
        guard let http = response as? HTTPURLResponse, (200 ..< 300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        return target.imageUrl
    }
}

// MARK: - UploadRequest

/// 그룹 사진의 업로드 주소를 요청한다.
private struct UploadRequest: Encodable {

    /// 서버의 채팅 이미지 분류다.
    let purpose = "CHAT"
    /// 그룹 사진 한 장의 서명 정보다.
    let files: [ImageFile]
}

// MARK: - ImageFile

/// 업로드할 원본 바이트와 일치해야 하는 값이다.
private struct ImageFile: Encodable {

    /// 사진 선택 단계에서 JPEG로 변환한 형식이다.
    let contentType = "image/jpeg"
    /// 변환 후 데이터의 바이트 수다.
    let size: Int
}

// MARK: - UploadTarget

/// 저장소에 올릴 주소와 그룹에 등록할 주소를 구분한다.
private struct UploadTarget: Decodable {

    /// 일회성 PUT 요청에 사용하는 서명된 주소다.
    let uploadUrl: URL
    /// 그룹 생성 요청에 전달하는 공개 주소다.
    let imageUrl: String
}
