import Combine
import Foundation

import ShouldIBuyDomain

// MARK: - PublishingShouldIBuyRepository

/// 받은 살까말까를 들고 있다가, 바뀌면 구독한 곳에 내보내는 구현. 무엇이 바뀔 때 어떤 값을 내보낼지는 여기서만 정한다.
/// 홈과 상세가 같은 글을 보도록 App이 하나만 만든다.
public actor PublishingShouldIBuyRepository {

    /// 받아 둔 목록. 받은 뒤에 마감한 글도 담는다. 받기 전이면 `nil`이고, 받았는데 글이 없으면 빈 배열이다. actor 안에서만 바꾼다.
    private nonisolated(unsafe) let summaries = CurrentValueSubject<[ShouldIBuySummary]?, Never>(nil)

    /// 등록 후 목록 조회로 아직 확인되지 않은 글의 ID다.
    private var pendingIDs: Set<ShouldIBuy.ID> = []

    /// 살까말까를 가져오고 저장하는 곳. 서버일 수도, Mock일 수도 있다.
    private let dataSource: any ShouldIBuyDataSource

    /// 목록을 받지 않은 채로 시작한다.
    public init(dataSource: any ShouldIBuyDataSource) {
        self.dataSource = dataSource
    }

    /// 받아 둔 목록에서 ID가 같은 글을 새 글로 바꾼다. 목록을 받기 전이거나 목록에 없는 글이면 아무것도 하지 않는다.
    private func replace(_ summary: ShouldIBuySummary) {
        guard var summaries = self.summaries.value,
              let index = summaries.firstIndex(where: { $0.shouldIBuy.id == summary.shouldIBuy.id })
        else {
            return
        }

        summaries[index] = summary
        self.summaries.send(summaries)
    }
}

// MARK: - ShouldIBuyRepository

extension PublishingShouldIBuyRepository: ShouldIBuyRepository {

    /// 마감한 글은 빼고 내보낸다.
    public nonisolated func summariesPublisher() -> AnyPublisher<[ShouldIBuySummary], Never> {
        self.summaries
            .compactMap(\.self)
            .map { summaries in
                let now = Date()
                return summaries.filter { !$0.shouldIBuy.vote.isClosed(at: now) }
            }
            .eraseToAnyPublisher()
    }

    public func loadSummaries() async throws {
        let summaries = try await self.dataSource.fetchSummaries()
        self.summaries.send(Self.merge(summaries, current: self.summaries.value ?? [], pending: &self.pendingIDs))
    }

    /// 마감한 글도 내보낸다. 받아 둔 목록에 없는 글이면 내보내지 않는다.
    public nonisolated func summaryPublisher(id: ShouldIBuy.ID) -> AnyPublisher<ShouldIBuySummary, Never> {
        self.summaries
            .compactMap { summaries in
                summaries?.first { $0.shouldIBuy.id == id }
            }
            .eraseToAnyPublisher()
    }

    public func loadSummary(id: ShouldIBuy.ID) async throws {
        try await self.replace(self.dataSource.fetchSummary(id: id))
    }

    public func vote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws {
        try await self.replace(self.dataSource.vote(id: id, choice: choice))
    }

    public func cancelVote(id: ShouldIBuy.ID) async throws {
        try await self.replace(self.dataSource.cancelVote(id: id))
    }

    public func closeVote(id: ShouldIBuy.ID, decision: Vote.Decision) async throws {
        try await self.replace(self.dataSource.closeVote(id: id, decision: decision))
    }

    public func delete(id: ShouldIBuy.ID) async throws {
        try await self.dataSource.delete(id: id)
        self.pendingIDs.remove(id)

        self.summaries.send(self.summaries.value?.filter { $0.shouldIBuy.id != id })
    }
}

// MARK: - VoteCreationRepository

extension PublishingShouldIBuyRepository: VoteCreationRepository {

    public func create(_ submission: VoteSubmission) async throws {
        let summary = try await self.dataSource.create(submission)
        // 첫 조회가 끝나기 전에는 새 글 하나로 전체 목록을 대체하지 않는다.
        guard let current = self.summaries.value else { return }
        let id = summary.shouldIBuy.id
        self.pendingIDs.insert(id)
        let rest = current.filter { $0.shouldIBuy.id != id }
        self.summaries.send([summary] + rest)
    }

    /// 작성 이전에 시작한 목록 요청도 새 글을 지우지 않도록 한다.
    static func merge(_ fetched: [ShouldIBuySummary], current: [ShouldIBuySummary],
                      pending: inout Set<ShouldIBuy.ID>) -> [ShouldIBuySummary] {
        var seen = Set<ShouldIBuy.ID>()
        let unique = fetched.filter { seen.insert($0.shouldIBuy.id).inserted }
        pending.subtract(seen)
        let now = Date()
        let recent = current.filter { pending.contains($0.shouldIBuy.id) && !$0.shouldIBuy.vote.isClosed(at: now) }
        pending = Set(recent.map(\.shouldIBuy.id))
        return recent + unique
    }
}
