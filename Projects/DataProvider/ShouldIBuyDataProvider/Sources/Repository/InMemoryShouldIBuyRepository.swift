import Combine
import Foundation

import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyRepository

/// 살까말까 목록을 메모리에 들고 있는 저장소. 서버가 생기기 전까지 쓴다.
///
/// 서버를 흉내 내는 가짜다. 득표 집계, 한 사람 한 표 확인처럼 실제로는 서버가 할 일을 여기서 대신 한다.
/// 앱 로직이 아니므로 다른 곳에서 이 계산을 가져다 쓰지 않는다.
public actor InMemoryShouldIBuyRepository {

    /// 서버가 들고 있는 것처럼 두는 목록 원본. actor 안에서만 바꾼다.
    private var summaries: [ShouldIBuySummary]

    /// 목록을 구독하는 쪽에 내보내는 통로. 구독하기 전에 내보낸 목록은 받지 못한다.
    private nonisolated(unsafe) let subject = PassthroughSubject<[ShouldIBuySummary], Never>()

    /// 살까말까 하나를 구독하는 쪽에 내보내는 통로. 구독하는 쪽이 식별자로 골라 받는다.
    private nonisolated(unsafe) let summarySubject = PassthroughSubject<ShouldIBuySummary, Never>()

    /// 샘플을 들고 시작한다.
    public init() {
        self.init(summaries: Self.sampleSummaries)
    }

    /// 처음 목록을 받아 만든다.
    public init(summaries: [ShouldIBuySummary]) {
        self.summaries = summaries
    }

    /// 내 표를 `transform`이 돌려준 선택지로 옮긴다. 원본만 바꾸고 내보내지 않는다. 없는 살까말까면 오류를 던진다.
    private func updateMyChoice(id: ShouldIBuy.ID, _ transform: (Vote.Choice?) -> Vote.Choice?) throws {
        guard let index = self.summaries.firstIndex(where: { $0.shouldIBuy.id == id }) else {
            throw InMemoryShouldIBuyRepositoryError.notFound(id: id)
        }

        let summary = self.summaries[index]
        let newChoice = transform(summary.myChoice)
        guard newChoice != summary.myChoice else { return }

        var shouldIBuy = summary.shouldIBuy
        if let oldChoice = summary.myChoice {
            shouldIBuy.vote.counts[oldChoice, default: 0] -= 1
        }
        if let newChoice {
            shouldIBuy.vote.counts[newChoice, default: 0] += 1
        }
        self.summaries[index] = ShouldIBuySummary(
            shouldIBuy: shouldIBuy,
            myChoice: newChoice,
            commentCount: summary.commentCount
        )
    }
}

// MARK: - 댓글 저장소가 쓰는 서버 흉내

extension InMemoryShouldIBuyRepository {

    /// 내 투표를 돌려준다. 댓글을 올릴 때 서버가 그 시점의 내 투표를 댓글에 붙이는 일을 흉내 낸다.
    func myChoice(id: ShouldIBuy.ID) throws -> Vote.Choice? {
        guard let summary = self.summaries.first(where: { $0.shouldIBuy.id == id }) else {
            throw InMemoryShouldIBuyRepositoryError.notFound(id: id)
        }

        return summary.myChoice
    }

    /// 댓글 수를 하나 늘린다. 원본만 바꾸고 내보내지 않는다. 서버가 댓글 수를 세는 일을 흉내 낸다.
    func increaseCommentCount(id: ShouldIBuy.ID) throws {
        guard let index = self.summaries.firstIndex(where: { $0.shouldIBuy.id == id }) else {
            throw InMemoryShouldIBuyRepositoryError.notFound(id: id)
        }

        let summary = self.summaries[index]
        self.summaries[index] = ShouldIBuySummary(
            shouldIBuy: summary.shouldIBuy,
            myChoice: summary.myChoice,
            commentCount: summary.commentCount + 1
        )
    }
}

// MARK: - ShouldIBuyRepository

extension InMemoryShouldIBuyRepository: ShouldIBuyRepository {

    /// 목록을 구독한다. 목록이나 살까말까 하나를 다시 받아 올 때 받는다.
    public nonisolated func summariesPublisher() -> AnyPublisher<[ShouldIBuySummary], Never> {
        self.subject.eraseToAnyPublisher()
    }

    /// 들고 있는 목록을 서버에서 받아 온 것처럼 내보낸다.
    public func loadSummaries() async throws {
        self.subject.send(self.summaries)
    }

    /// 살까말까 하나를 구독한다. 그 살까말까를 다시 받아 올 때 받는다.
    public nonisolated func summaryPublisher(id: ShouldIBuy.ID) -> AnyPublisher<ShouldIBuySummary, Never> {
        self.summarySubject
            .filter { $0.shouldIBuy.id == id }
            .eraseToAnyPublisher()
    }

    /// 들고 있는 살까말까 하나를 서버에서 받아 온 것처럼 내보내고, 목록에도 반영해 내보낸다. 없으면 오류를 던진다.
    public func refreshSummary(id: ShouldIBuy.ID) async throws {
        guard let summary = self.summaries.first(where: { $0.shouldIBuy.id == id }) else {
            throw InMemoryShouldIBuyRepositoryError.notFound(id: id)
        }

        self.summarySubject.send(summary)
        self.subject.send(self.summaries)
    }

    /// 투표 전이면 고른 쪽에 표를 더한다.
    public func vote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws {
        try self.updateMyChoice(id: id) { myChoice in
            myChoice ?? choice
        }
    }

    /// 이미 투표했으면 내 표를 고른 쪽으로 옮긴다.
    public func changeVote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws {
        try self.updateMyChoice(id: id) { myChoice in
            myChoice == nil ? nil : choice
        }
    }

    /// 내 선택이 취소하려는 선택지와 같으면 표를 뺀다.
    public func cancelVote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws {
        try self.updateMyChoice(id: id) { myChoice in
            myChoice == choice ? nil : myChoice
        }
    }
}

// MARK: - InMemoryShouldIBuyRepositoryError

/// 메모리 저장소가 던지는 오류.
enum InMemoryShouldIBuyRepositoryError: Error {

    /// 저장소에 없는 살까말까다.
    case notFound(id: ShouldIBuy.ID)
}
