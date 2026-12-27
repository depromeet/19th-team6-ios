import Foundation

import Network
import ShouldIBuyDomain

// MARK: - RemoteVoteCreationRepository

/// 작성 결과를 홈으로 전달한다. 목록 조회와 투표 처리는 기존 저장소가 맡는다.
public struct RemoteVoteCreationRepository: VoteCreationRepository {

    private let client: APIClient
    private let onCreated: @Sendable (ShouldIBuy) async -> Void

    public init(client: APIClient, onCreated: @escaping @Sendable (ShouldIBuy) async -> Void) {
        self.client = client
        self.onCreated = onCreated
    }

    /// #58의 목록 요청에서 작성자 탭만 사용한다.
    public static func loadMine(client: APIClient) async throws -> [ShouldIBuySummary] {
        let response = try await client.send(ShouldIBuyAPI.fetchSummaries(scope: .mine))
        return try response.toDomain()
    }

    public func create(_ submission: VoteSubmission) async throws {
        let uploader = PresignedImageUploader(client: self.client)
        let body = try await VoteCreateRequest(submission) { photos in
            try await uploader.upload(photos, purpose: .vote)
        }
        try Task.checkCancellation()
        let response = try await self.send(body)
        guard let post = try? response.post(for: submission) else {
            throw VoteCreationError.confirmationUnavailable
        }
        await self.onCreated(post)
    }

    private func send(_ body: VoteCreateRequest) async throws -> CreatedVoteResponse {
        let endpoint = ShouldIBuyAPI.create(body)
        do {
            return try await self.client.send(endpoint)
        } catch {
            switch error {
            case let .server(_, body) where body?.code == "S010":
                throw VoteCreationError.membershipChanged
            case .decoding, .transport:
                throw VoteCreationError.confirmationUnavailable
            default:
                throw error
            }
        }
    }
}

// MARK: - CreatedVoteResponse

/// 작성 응답에서 홈에 필요한 서버 식별자와 상품, 마감 시각만 읽는다.
struct CreatedVoteResponse: Decodable {

    let shouldIBuy: ShouldIBuySummaryResponse

    func post(for submission: VoteSubmission) throws -> ShouldIBuy {
        try self.shouldIBuy.post(submission: submission)
    }
}
