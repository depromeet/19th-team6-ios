import Combine
import Foundation

import GroupDomain
import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyRepository

/// 살까말까 목록을 메모리에 들고 있는 저장소. 데모에서 쓴다.
///
/// 서버를 흉내 내는 가짜다. 득표 집계, 한 사람 한 표 확인처럼 실제로는 서버가 할 일을 여기서 대신 한다.
/// 앱 로직이 아니므로 다른 곳에서 이 계산을 가져다 쓰지 않는다.
public actor InMemoryShouldIBuyRepository {

    /// 지금 목록. 마감한 글도 담는다. 처음 받은 목록으로 시작하고, 구독하면 지금 값을 바로 받는다. actor 안에서만 바꾼다.
    private nonisolated(unsafe) let subject: CurrentValueSubject<[ShouldIBuySummary], Never>

    /// 서버만 아는 글별 공유 그룹. 댓글을 올릴 때 작성자의 그룹을 고르는 데 쓴다.
    private let sharedGroups: [ShouldIBuy.ID: [GroupSummary]]

    /// 샘플을 들고 시작한다.
    public init() {
        self.init(summaries: Self.sampleSummaries)
    }

    /// 처음 목록을 받아 만든다. 공유 그룹은 샘플의 것을 쓴다.
    public init(summaries: [ShouldIBuySummary]) {
        self.subject = CurrentValueSubject(summaries)
        self.sharedGroups = Self.sampleSharedGroups
    }

    /// 내 표를 `newChoice`로 옮기고, 바뀐 목록을 내보낸다. `nil`이면 표를 뺀다. 없거나 마감한 살까말까면 오류를 던진다.
    private func updateMyChoice(id: ShouldIBuy.ID, to newChoice: Vote.Choice?) throws {
        let index = try self.index(of: id)
        let summary = self.subject.value[index]
        let vote = summary.shouldIBuy.vote
        guard !vote.isClosed(at: Date()) else {
            throw InMemoryShouldIBuyRepositoryError.closed(id: id)
        }

        guard newChoice != summary.myChoice else { return }

        var counts = vote.counts
        if let oldChoice = summary.myChoice {
            counts[oldChoice, default: 0] -= 1
        }
        if let newChoice {
            counts[newChoice, default: 0] += 1
        }
        self.replace(
            at: index,
            vote: Vote(kind: vote.kind, counts: counts, closesAt: vote.closesAt, decision: vote.decision),
            myChoice: newChoice,
            commentCount: summary.commentCount
        )
    }

    /// 투표, 내 선택, 댓글 수를 새 값으로 바꾼 살까말까를 그 자리에 넣고, 바뀐 목록을 내보낸다.
    private func replace(at index: Int, vote: Vote, myChoice: Vote.Choice?, commentCount: Int) {
        let summary = self.subject.value[index]
        let shouldIBuy = summary.shouldIBuy
        self.subject.value[index] = ShouldIBuySummary(
            shouldIBuy: ShouldIBuy(
                id: shouldIBuy.id,
                author: shouldIBuy.author,
                title: shouldIBuy.title,
                content: shouldIBuy.content,
                vote: vote
            ),
            isMine: summary.isMine,
            myChoice: myChoice,
            commentCount: commentCount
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

    /// 살까말까를 돌려준다. 댓글을 올릴 때 서버가 그 시점의 내 투표를 댓글에 붙이는 일을 흉내 낸다.
    func summary(id: ShouldIBuy.ID) throws -> ShouldIBuySummary {
        try self.subject.value[self.index(of: id)]
    }

    /// 글의 공유 그룹. 댓글을 올릴 때 서버가 작성자의 그룹을 댓글에 붙이는 일을 흉내 낸다.
    func sharedGroups(id: ShouldIBuy.ID) -> [GroupSummary] {
        self.sharedGroups[id] ?? []
    }

    /// 댓글 수를 `difference`만큼 바꾸고, 바뀐 목록을 내보낸다. 서버가 댓글 수를 세는 일을 흉내 낸다. 0 밑으로는 내려가지 않는다.
    /// 예: 댓글을 올리면 `1`, 지우면 `-1`
    func changeCommentCount(id: ShouldIBuy.ID, by difference: Int) throws {
        let index = try self.index(of: id)
        let summary = self.subject.value[index]
        self.replace(
            at: index,
            vote: summary.shouldIBuy.vote,
            myChoice: summary.myChoice,
            commentCount: max(summary.commentCount + difference, 0)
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

    /// 이미 최신 목록을 들고 있어서 하는 일이 없다.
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
    public func loadSummary(id: ShouldIBuy.ID) async throws {
        _ = try self.summary(id: id)
    }

    /// 내 표를 고른 쪽으로 옮긴다. 투표 전이면 고른 쪽에 표를 더한다.
    public func vote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws {
        try self.updateMyChoice(id: id, to: choice)
    }

    /// 내 표를 뺀다. 투표 전이면 아무 일도 하지 않는다.
    public func cancelVote(id: ShouldIBuy.ID) async throws {
        try self.updateMyChoice(id: id, to: nil)
    }

    /// 결정을 남기고, 바뀐 목록을 내보낸다. 이미 마감했으면 오류를 던진다.
    public func closeVote(id: ShouldIBuy.ID, decision: Vote.Decision) async throws {
        let index = try self.index(of: id)
        let summary = self.subject.value[index]
        let vote = summary.shouldIBuy.vote
        guard !vote.isClosed(at: Date()) else {
            throw InMemoryShouldIBuyRepositoryError.closed(id: id)
        }

        self.replace(
            at: index,
            vote: Vote(kind: vote.kind, counts: vote.counts, closesAt: vote.closesAt, decision: decision),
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

// MARK: - InMemoryShouldIBuyRepository + VoteCreationRepository

extension InMemoryShouldIBuyRepository: VoteCreationRepository {

    /// 데모에서는 사진을 업로드하지 않고 등록 결과를 기존 구독에 전달한다.
    public func create(_ submission: VoteSubmission) async throws {
        func product(_ input: VoteSubmission.Product, id: Int64) -> Vote.Product {
            Vote.Product(id: id, name: input.name, price: input.price, imageURLs: [], link: input.link)
        }

        let kind: Vote.Kind = switch submission.products {
        case let .single(item): .single(product(item, id: 1))
        case let .comparison(a, b): .choice([product(a, id: 1), product(b, id: 2)])
        }
        let deadline = Date().addingTimeInterval(TimeInterval(submission.duration.rawValue * 3600))
        let post = ShouldIBuy(
            id: (self.subject.value.map(\.shouldIBuy.id).max() ?? 0) + 1,
            author: SampleMember.all[0].profile,
            title: submission.title,
            content: submission.content,
            vote: Vote(kind: kind, counts: [:], closesAt: deadline, decision: nil)
        )
        self.subject.value.insert(
            ShouldIBuySummary(shouldIBuy: post, isMine: true, myChoice: nil, commentCount: 0),
            at: 0
        )
    }
}
