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
        let response: ShouldIBuyListResponse = try await self.client.send(ShouldIBuyAPI.fetchSummaries())
        return try response.toDomain()
    }

    public func fetchSummary(id: ShouldIBuy.ID) async throws -> ShouldIBuySummary {
        let response: ShouldIBuyDetailResponse = try await self.client.send(ShouldIBuyAPI.fetchDetail(id: id))
        return try response.toDomain()
    }

    public func vote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws -> ShouldIBuySummary {
        let endpoint = ShouldIBuyAPI.vote(id: id, request: VoteRequest(choice: choice))
        let response: ShouldIBuyDetailResponse = try await self.client.send(endpoint)
        return try response.toDomain()
    }

    public func cancelVote(id: ShouldIBuy.ID) async throws -> ShouldIBuySummary {
        let response: ShouldIBuyDetailResponse = try await self.client.send(ShouldIBuyAPI.cancelVote(id: id))
        return try response.toDomain()
    }

    public func closeVote(id: ShouldIBuy.ID, decision: Vote.Decision) async throws -> ShouldIBuySummary {
        let endpoint = ShouldIBuyAPI.decide(id: id, request: DecisionRequest(decision: decision))
        let response: ShouldIBuyDetailResponse = try await self.client.send(endpoint)
        return try response.toDomain()
    }

    public func delete(id: ShouldIBuy.ID) async throws {
        let _: EmptyResponse = try await self.client.send(ShouldIBuyAPI.delete(id: id))
    }
}
