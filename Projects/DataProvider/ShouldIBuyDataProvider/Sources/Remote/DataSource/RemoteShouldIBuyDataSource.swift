import Foundation

import DataProviderUtils
import Network
import ShouldIBuyDomain

// MARK: - RemoteShouldIBuyDataSource

/// 서버 API로 살까말까를 가져오고 저장하는 구현.
public struct RemoteShouldIBuyDataSource: Sendable {

    /// 서버에 요청을 보내는 통로.
    private let client: APIClient

    /// 구현을 만든다. 만들 때는 요청을 보내지 않는다.
    public init(client: APIClient) {
        self.client = client
    }
}

// MARK: - ShouldIBuyDataSource

extension RemoteShouldIBuyDataSource: ShouldIBuyDataSource {

    /// 그룹 글과 내 글을 서버에서 한 번에 받는다. 서버가 투표 중인 글만 준다.
    public func fetchSummaries() async throws -> [ShouldIBuySummary] {
        let response: ShouldIBuyListResponse = try await self.client.sendShouldIBuy(ShouldIBuyAPI.fetchSummaries())
        return try response.toDomain()
    }

    public func fetchSummary(id: ShouldIBuy.ID) async throws -> ShouldIBuySummary {
        let response: ShouldIBuyDetailResponse = try await self.client.sendShouldIBuy(ShouldIBuyAPI.fetchDetail(id: id))
        return try response.toDomain()
    }

    public func vote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws -> ShouldIBuySummary {
        let endpoint = ShouldIBuyAPI.vote(id: id, request: VoteRequest(choice: choice))
        let response: ShouldIBuyDetailResponse = try await self.client.sendShouldIBuy(endpoint)
        return try response.toDomain()
    }

    public func cancelVote(id: ShouldIBuy.ID) async throws -> ShouldIBuySummary {
        let response: ShouldIBuyDetailResponse = try await self.client.sendShouldIBuy(ShouldIBuyAPI.cancelVote(id: id))
        return try response.toDomain()
    }

    public func closeVote(id: ShouldIBuy.ID, decision: Vote.Decision) async throws -> ShouldIBuySummary {
        let endpoint = ShouldIBuyAPI.decide(id: id, request: DecisionRequest(decision: decision))
        let response: ShouldIBuyDetailResponse = try await self.client.sendShouldIBuy(endpoint)
        return try response.toDomain()
    }

    public func delete(id: ShouldIBuy.ID) async throws {
        let _: EmptyResponse = try await self.client.sendShouldIBuy(ShouldIBuyAPI.delete(id: id))
    }
}

extension RemoteShouldIBuyDataSource {

    static func makeRequest(
        _ submission: VoteSubmission,
        upload: ([Data]) async throws -> [URL]
    ) async throws -> VoteCreateRequest {
        guard submission.audience.ids.allSatisfy({ $0 > 0 }) else {
            throw VoteCreationError.membershipChanged
        }
        let items: [VoteSubmission.Product] = switch submission.products {
        case let .single(item): [item]
        case let .comparison(a, b): [a, b]
        }
        var products: [VoteCreateRequest.Product] = []
        for item in items {
            try Task.checkCancellation()
            let urls = item.photos.isEmpty ? [] : try await upload(item.photos)
            products.append(.init(name: item.name, price: item.price, linkUrl: item.link, imageUrls: urls))
        }
        return VoteCreateRequest(submission, products: products)
    }

    public func create(_ submission: VoteSubmission) async throws -> ShouldIBuySummary {
        let uploader = PresignedImageUploader(client: self.client)
        let request = try await Self.makeRequest(submission) { photos in
            try await uploader.upload(photos, purpose: .vote)
        }
        try Task.checkCancellation()
        let summary: ShouldIBuySummary
        do {
            let response = try await self.client.send(ShouldIBuyAPI.create(request))
            summary = try response.toDomain()
        } catch let error as NetworkError {
            switch error {
            case let .server(_, body) where body?.code == "S010":
                throw VoteCreationError.membershipChanged
            case .decoding, .transport:
                throw VoteCreationError.confirmationUnavailable
            default:
                throw error
            }
        } catch {
            throw VoteCreationError.confirmationUnavailable
        }

        return summary
    }
}
