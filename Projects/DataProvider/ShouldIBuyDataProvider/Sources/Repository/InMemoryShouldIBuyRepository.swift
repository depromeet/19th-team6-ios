import Combine
import Foundation

import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyRepository

/// 살까말까 목록을 메모리에 들고 있는 저장소. 서버가 생기기 전까지 쓴다.
///
/// 서버를 흉내 내는 가짜다. 득표 집계, 한 사람 한 표 확인처럼 실제로는 서버가 할 일을 여기서 대신 한다.
/// 앱 로직이 아니므로 다른 곳에서 이 계산을 가져다 쓰지 않는다.
public actor InMemoryShouldIBuyRepository {

    /// 지금 목록. 마감한 글도 담는다. 처음 받은 목록으로 시작하고, 구독하면 지금 값을 바로 받는다. actor 안에서만 바꾼다.
    private nonisolated(unsafe) let subject: CurrentValueSubject<[ShouldIBuySummary], Never>

    /// 샘플을 들고 시작한다.
    public init() {
        self.init(summaries: Self.sampleSummaries)
    }

    /// 처음 목록을 받아 만든다.
    public init(summaries: [ShouldIBuySummary]) {
        self.subject = CurrentValueSubject(summaries)
    }

    /// 내 표를 `transform`이 돌려준 선택지로 옮기고, 바뀐 목록을 내보낸다. 없거나 마감한 살까말까면 오류를 던진다.
    private func updateMyChoice(id: ShouldIBuy.ID, _ transform: (Vote.Choice?) -> Vote.Choice?) throws {
        let index = try self.index(of: id)
        let summary = self.subject.value[index]
        guard !summary.shouldIBuy.vote.isClosed(at: Date()) else {
            throw InMemoryShouldIBuyRepositoryError.closed(id: id)
        }

        let newChoice = transform(summary.myChoice)
        guard newChoice != summary.myChoice else { return }

        var shouldIBuy = summary.shouldIBuy
        if let oldChoice = summary.myChoice {
            shouldIBuy.vote.counts[oldChoice, default: 0] -= 1
        }
        if let newChoice {
            shouldIBuy.vote.counts[newChoice, default: 0] += 1
        }
        self.subject.value[index] = ShouldIBuySummary(
            shouldIBuy: shouldIBuy,
            isMine: summary.isMine,
            myChoice: newChoice,
            commentCount: summary.commentCount
        )
    }

    /// 목록에서 살까말까의 위치. 없으면 오류를 던진다.
    private func index(of id: ShouldIBuy.ID) throws -> Int {
        guard let index = self.subject.value.firstIndex(where: { $0.shouldIBuy.id == id }) else {
            throw InMemoryShouldIBuyRepositoryError.notFound(id: id)
        }

        return index
    }
}

// MARK: - 댓글 저장소가 쓰는 서버 흉내

extension InMemoryShouldIBuyRepository {

    /// 살까말까를 돌려준다. 댓글을 올릴 때 서버가 그 시점의 내 투표와 그룹을 댓글에 붙이는 일을 흉내 낸다.
    func summary(id: ShouldIBuy.ID) throws -> ShouldIBuySummary {
        guard let summary = self.subject.value.first(where: { $0.shouldIBuy.id == id }) else {
            throw InMemoryShouldIBuyRepositoryError.notFound(id: id)
        }

        return summary
    }

    /// 댓글 수를 하나 늘리고, 바뀐 목록을 내보낸다. 서버가 댓글 수를 세는 일을 흉내 낸다.
    func increaseCommentCount(id: ShouldIBuy.ID) throws {
        guard let index = self.subject.value.firstIndex(where: { $0.shouldIBuy.id == id }) else {
            throw InMemoryShouldIBuyRepositoryError.notFound(id: id)
        }

        let summary = self.subject.value[index]
        self.subject.value[index] = ShouldIBuySummary(
            shouldIBuy: summary.shouldIBuy,
            isMine: summary.isMine,
            myChoice: summary.myChoice,
            commentCount: summary.commentCount + 1
        )
    }

    /// 댓글 수를 하나 줄이고, 바뀐 목록을 내보낸다. 0 밑으로는 내려가지 않는다.
    func decreaseCommentCount(id: ShouldIBuy.ID) throws {
        let index = try self.index(of: id)
        let summary = self.subject.value[index]
        self.subject.value[index] = ShouldIBuySummary(
            shouldIBuy: summary.shouldIBuy,
            isMine: summary.isMine,
            myChoice: summary.myChoice,
            commentCount: max(summary.commentCount - 1, 0)
        )
    }
}

// MARK: - ShouldIBuyRepository

extension InMemoryShouldIBuyRepository: ShouldIBuyRepository {

    /// 투표 중인 글만 골라 목록을 구독한다. 서버가 투표 중인 목록만 주는 일을 흉내 낸다. 지금 목록을 바로 받고, 그 뒤로는 바뀔 때마다 받는다.
    public nonisolated func summariesPublisher() -> AnyPublisher<[ShouldIBuySummary], Never> {
        self.subject
            .map { summaries in
                let now = Date()
                return summaries.filter { !$0.shouldIBuy.vote.isClosed(at: now) }
            }
            .eraseToAnyPublisher()
    }

    /// 이미 최신 목록을 들고 있어서 하는 일이 없다. 서버 구현에서는 목록을 받아 와 통째로 바꾼다.
    public func loadSummaries() async throws {}

    /// 살까말까 하나를 구독한다. 마감한 글도 받는다. 목록에 있으면 바로 받고, 그 뒤로는 목록이 바뀔 때마다 받는다.
    public nonisolated func summaryPublisher(id: ShouldIBuy.ID) -> AnyPublisher<ShouldIBuySummary, Never> {
        self.subject
            .compactMap { summaries in
                summaries.first { $0.shouldIBuy.id == id }
            }
            .eraseToAnyPublisher()
    }

    /// 이미 최신 값을 들고 있어서 있는지만 확인한다. 없으면 오류를 던진다.
    /// 서버 구현에서는 하나를 받아 와 목록에서 그 하나만 바꾼다.
    public func loadSummary(id: ShouldIBuy.ID) async throws {
        _ = try self.summary(id: id)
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

    /// 결정을 남기고 마감 시각을 지금으로 당긴 뒤, 바뀐 목록을 내보낸다. 이미 마감했으면 오류를 던진다.
    public func closeVote(id: ShouldIBuy.ID, decision: Vote.Decision) async throws {
        let index = try self.index(of: id)
        let summary = self.subject.value[index]
        let now = Date()
        var shouldIBuy = summary.shouldIBuy
        guard !shouldIBuy.vote.isClosed(at: now) else {
            throw InMemoryShouldIBuyRepositoryError.closed(id: id)
        }

        shouldIBuy.vote.closesAt = now
        shouldIBuy.vote.decision = decision
        self.subject.value[index] = ShouldIBuySummary(
            shouldIBuy: shouldIBuy,
            isMine: summary.isMine,
            myChoice: summary.myChoice,
            commentCount: summary.commentCount
        )
    }

    /// 목록에서 지우고, 바뀐 목록을 내보낸다.
    public func delete(id: ShouldIBuy.ID) async throws {
        let index = try self.index(of: id)
        self.subject.value.remove(at: index)
    }
}

// MARK: - InMemoryShouldIBuyRepositoryError

/// 메모리 저장소가 던지는 오류.
enum InMemoryShouldIBuyRepositoryError: Error {

    /// 저장소에 없는 살까말까다.
    case notFound(id: ShouldIBuy.ID)

    /// 이미 마감한 살까말까다.
    case closed(id: ShouldIBuy.ID)
}
