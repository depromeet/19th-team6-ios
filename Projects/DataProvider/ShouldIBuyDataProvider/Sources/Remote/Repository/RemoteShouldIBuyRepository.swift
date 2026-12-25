import Combine

import Network
import ShouldIBuyDomain

// MARK: - RemoteShouldIBuyRepository

/// 서버 API로 살까말까를 가져오고, 받은 글을 들고 있으면서 구독에 내보내는 구현.
/// 홈과 상세가 같은 글을 보게 하려면 앱 전체에서 하나만 만들어 같이 써야 한다.
public actor RemoteShouldIBuyRepository {

    /// 서버에 요청을 보내는 통로.
    private let client: APIClient

    /// 서버에서 받은 목록. 받기 전이면 빈 배열이다. 구독하면 지금 값을 바로 받는다. actor 안에서만 바꾼다.
    private nonisolated(unsafe) let subject = CurrentValueSubject<[ShouldIBuySummary], Never>([])

    /// 구현을 만든다. 만들 때는 요청을 보내지 않는다.
    public init(client: APIClient) {
        self.client = client
    }

    /// 서버에 요청을 보내고, 응답으로 온 최신 글을 들고 있는 목록에 반영한다.
    /// 응답으로 글 하나를 주는 상세 조회, 투표, 투표 취소, 마감이 같이 쓴다. 요청이 실패하면 목록은 그대로다.
    private func sendAndReplace(_ endpoint: Endpoint<ShouldIBuyDetailResponse>) async throws {
        let response: ShouldIBuyDetailResponse = try await self.client.send(endpoint)
        let summary = try response.toDomain()
        self.replace(summary)
    }

    /// 서버에 요청하지 않고, 들고 있는 목록에서 ID가 같은 글만 새 글로 바꿔 구독자(홈, 상세)에게 내보낸다.
    /// 목록에 없는 글이면 아무것도 하지 않는다.
    private func replace(_ summary: ShouldIBuySummary) {
        var summaries = self.subject.value
        guard let index = summaries.firstIndex(where: { $0.shouldIBuy.id == summary.shouldIBuy.id }) else {
            return
        }

        summaries[index] = summary
        self.subject.send(summaries)
    }
}

// MARK: - ShouldIBuyRepository

extension RemoteShouldIBuyRepository: ShouldIBuyRepository {

    /// 이 범위의 글만 서버가 준 순서대로 내보낸다. 서버가 투표 중인 글만 준다. 목록을 받기 전이면 빈 배열을 내보낸다.
    public nonisolated func summariesPublisher(
        scope: ShouldIBuyScope
    ) -> AnyPublisher<[ShouldIBuySummary], Never> {
        self.subject
            .map { summaries in summaries.filter { $0.isMine == (scope == .mine) } }
            .eraseToAnyPublisher()
    }

    /// 이 범위의 목록을 서버에서 받아, 들고 있는 목록에서 그 범위의 글만 바꾼다. 실패하면 목록은 그대로다.
    public func loadSummaries(scope: ShouldIBuyScope) async throws {
        let isMine = scope == .mine
        let response = try await self.client.send(ShouldIBuyAPI.fetchSummaries(scope: isMine ? .mine : .group))
        let received = try response.toDomain()
        self.subject.send(self.subject.value.filter { $0.isMine != isMine } + received)
    }

    /// 목록에 있으면 바로 내보내고, 그 뒤로는 목록이 바뀔 때마다 내보낸다. 마감한 글도 내보낸다.
    public nonisolated func summaryPublisher(id: ShouldIBuy.ID) -> AnyPublisher<ShouldIBuySummary, Never> {
        self.subject
            .compactMap { summaries in
                summaries.first { $0.shouldIBuy.id == id }
            }
            .eraseToAnyPublisher()
    }

    /// 글 하나의 최신 상태를 서버에서 받아, 목록의 그 글을 바꾼다.
    public func loadSummary(id: ShouldIBuy.ID) async throws {
        try await self.sendAndReplace(ShouldIBuyAPI.fetchDetail(id: id))
    }

    /// 서버에 투표를 저장하고, 응답으로 온 글로 목록의 그 글을 바꾼다. 이미 투표했으면 고른 쪽으로 옮긴다.
    public func vote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws {
        try await self.sendAndReplace(ShouldIBuyAPI.vote(id: id, request: VoteRequest(choice: choice)))
    }

    /// 서버에서 내 투표를 취소하고, 응답으로 온 글로 목록의 그 글을 바꾼다.
    public func cancelVote(id: ShouldIBuy.ID) async throws {
        try await self.sendAndReplace(ShouldIBuyAPI.cancelVote(id: id))
    }

    /// 서버에 결정을 저장해 투표를 마감하고, 응답으로 온 글로 목록의 그 글을 바꾼다. 마감한 글도 목록에 남는다.
    public func closeVote(id: ShouldIBuy.ID, decision: Vote.Decision) async throws {
        try await self.sendAndReplace(ShouldIBuyAPI.decide(id: id, request: DecisionRequest(decision: decision)))
    }

    /// 서버에서 글을 지우고, 성공하면 목록에서도 뺀다. 응답이 비어 있어서 목록에서 직접 뺀다.
    public func delete(id: ShouldIBuy.ID) async throws {
        _ = try await self.client.send(ShouldIBuyAPI.delete(id: id))
        self.subject.send(self.subject.value.filter { $0.shouldIBuy.id != id })
    }
}
