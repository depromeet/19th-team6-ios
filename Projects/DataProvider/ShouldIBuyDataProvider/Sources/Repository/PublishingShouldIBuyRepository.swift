import Combine
import Foundation

import ShouldIBuyDomain

// MARK: - PublishingShouldIBuyRepository

/// 받은 살까말까를 들고 있다가, 바뀌면 구독한 곳에 내보내는 구현. 무엇이 바뀔 때 어떤 값을 내보낼지는 여기서만 정한다.
/// 홈과 상세가 같은 글을 보도록 App이 하나만 만든다.
public actor PublishingShouldIBuyRepository {

    /// 받아 둔 목록. 받은 뒤에 마감한 글도 담는다. 받기 전이면 `nil`이고, 받았는데 글이 없으면 빈 배열이다. actor 안에서만 바꾼다.
    private nonisolated(unsafe) let summaries = CurrentValueSubject<[ShouldIBuySummary]?, Never>(nil)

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
        self.summaries.send(summaries)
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

        self.summaries.send(self.summaries.value?.filter { $0.shouldIBuy.id != id })
    }
}
