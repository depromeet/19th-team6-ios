import Combine
import Foundation

import Network
import ShouldIBuyDomain

// MARK: - RemoteShouldIBuyRepository

/// 서버 API로 살까말까를 가져오고, 받은 글을 들고 있으면서 구독에 내보내는 구현.
/// 홈과 상세가 같은 글을 보게 하려면 앱 전체에서 하나만 만들어 같이 써야 한다.
public actor RemoteShouldIBuyRepository {

    /// 서버에 요청을 보내는 통로. App이 만든 하나를 여러 Repository가 같이 쓴다.
    private let client: APIClient

    /// 지금까지 받은 글. 구독하면 지금 값을 바로 받는다. actor 안에서만 바꾼다.
    private nonisolated(unsafe) let subject = CurrentValueSubject<ReceivedPosts, Never>(ReceivedPosts())

    /// 요청을 보내거나 변경을 반영할 때마다 하나씩 늘어나는 번호. 무엇이 먼저였는지 비교할 때 쓴다.
    private var lastNumber = 0

    /// 구현을 만든다. 만들 때는 요청을 보내지 않는다.
    public init(client: APIClient) {
        self.client = client
    }

    /// 다음 번호를 매긴다.
    private func makeNumber() -> Int {
        self.lastNumber += 1
        return self.lastNumber
    }

    /// 투표, 취소, 마감을 보내고, 응답으로 온 글을 반영한다.
    private func sendChange(_ endpoint: Endpoint<ShouldIBuyDetailResponse>) async throws {
        let sentNumber = self.makeNumber()
        let response: ShouldIBuyDetailResponse = try await self.client.send(endpoint)
        let summary = try response.toDomain()

        self.subject.value.applyChange(summary, sentNumber: sentNumber, appliedNumber: self.makeNumber())
    }
}

// MARK: - ShouldIBuyRepository

extension RemoteShouldIBuyRepository: ShouldIBuyRepository {

    /// 목록을 처음 받기 전에는 내보내지 않는다. 그 뒤로는 서버가 준 순서대로, 투표 중인 글만 내보낸다.
    public nonisolated func summariesPublisher() -> AnyPublisher<[ShouldIBuySummary], Never> {
        self.subject
            .compactMap { posts in
                let now = Date()
                return posts.list?.filter { !$0.shouldIBuy.vote.isClosed(at: now) }
            }
            .eraseToAnyPublisher()
    }

    public func loadSummaries() async throws {
        let sentNumber = self.makeNumber()
        let response: ShouldIBuyListResponse = try await self.client.send(ShouldIBuyAPI.fetchGroupSummaries)

        try self.subject.value.applyList(response.toDomain(), sentNumber: sentNumber)
    }

    /// 받은 글이면 바로 내보내고, 그 뒤로는 받은 글이 바뀔 때마다 내보낸다. 마감한 글도 내보낸다.
    public nonisolated func summaryPublisher(id: ShouldIBuy.ID) -> AnyPublisher<ShouldIBuySummary, Never> {
        self.subject
            .compactMap { $0.summary(id: id) }
            .eraseToAnyPublisher()
    }

    public func loadSummary(id: ShouldIBuy.ID) async throws {
        let sentNumber = self.makeNumber()
        let response: ShouldIBuyDetailResponse = try await self.client.send(ShouldIBuyAPI.fetchDetail(id: id))

        try self.subject.value.applyDetail(response.toDomain(), sentNumber: sentNumber)
    }

    public func vote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws {
        try await self.sendChange(ShouldIBuyAPI.vote(id: id, request: VoteRequest(choice: choice)))
    }

    public func cancelVote(id: ShouldIBuy.ID) async throws {
        try await self.sendChange(ShouldIBuyAPI.cancelVote(id: id))
    }

    public func closeVote(id: ShouldIBuy.ID, decision: Vote.Decision) async throws {
        try await self.sendChange(ShouldIBuyAPI.decide(id: id, request: DecisionRequest(decision: decision)))
    }

    /// 응답이 비어 있어서, 성공하면 들고 있던 글을 직접 뺀다.
    public func delete(id: ShouldIBuy.ID) async throws {
        _ = try await self.client.send(ShouldIBuyAPI.delete(id: id))
        self.subject.value.remove(id: id)
    }
}
