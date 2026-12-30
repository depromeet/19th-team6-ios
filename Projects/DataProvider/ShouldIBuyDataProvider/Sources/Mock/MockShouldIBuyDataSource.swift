import Foundation

import GroupDomain
import ShouldIBuyDomain

// MARK: - MockShouldIBuyDataSource

/// 서버 없이 메모리에 살까말까 목록을 들고 있는 구현. 데모에서 쓴다. 바뀐 글을 화면에 알리지는 않는다.
///
/// 서버를 흉내 내는 가짜다. 득표 집계, 한 사람 한 표 확인처럼 실제로는 서버가 할 일을 여기서 대신 한다.
/// 앱 로직이 아니므로 다른 곳에서 이 계산을 가져다 쓰지 않는다.
public actor MockShouldIBuyDataSource {

    /// 지금 목록. 마감한 글도 담는다.
    private var summaries: [ShouldIBuySummary]

    /// 서버만 아는 글별 공유 그룹. 댓글을 올릴 때 작성자의 그룹을 고르는 데 쓴다.
    private let sharedGroups: [ShouldIBuy.ID: [GroupSummary]]

    /// 샘플을 들고 시작한다.
    public init() {
        self.init(summaries: Self.sampleSummaries)
    }

    /// 처음 목록을 받아 만든다. 공유 그룹은 샘플의 것을 쓴다.
    public init(summaries: [ShouldIBuySummary]) {
        self.summaries = summaries
        self.sharedGroups = Self.sampleSharedGroups
    }

    /// 내 표를 `newChoice`로 옮기고, 바뀐 글을 돌려준다. `nil`이면 표를 뺀다. 없거나 마감한 살까말까면 오류를 던진다.
    private func updateMyChoice(id: ShouldIBuy.ID, to newChoice: Vote.Choice?) throws -> ShouldIBuySummary {
        let index = try self.index(of: id)
        let summary = self.summaries[index]
        let vote = summary.shouldIBuy.vote
        guard !vote.isClosed(at: Date()) else {
            throw MockShouldIBuyDataSourceError.closed(id: id)
        }

        guard newChoice != summary.myChoice else { return summary }

        var counts = vote.counts
        if let oldChoice = summary.myChoice {
            counts[oldChoice, default: 0] -= 1
        }
        if let newChoice {
            counts[newChoice, default: 0] += 1
        }
        return self.replace(
            at: index,
            vote: Vote(kind: vote.kind, counts: counts, closesAt: vote.closesAt, decision: vote.decision),
            myChoice: newChoice,
            commentCount: summary.commentCount
        )
    }

    /// 투표, 내 선택, 댓글 수를 새 값으로 바꾼 살까말까를 그 자리에 넣고 돌려준다.
    @discardableResult
    private func replace(
        at index: Int,
        vote: Vote,
        myChoice: Vote.Choice?,
        commentCount: Int
    ) -> ShouldIBuySummary {
        let summary = self.summaries[index]
        let shouldIBuy = summary.shouldIBuy
        let replaced = ShouldIBuySummary(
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
        self.summaries[index] = replaced
        return replaced
    }

    /// 목록에서 살까말까의 위치. 없으면 오류를 던진다.
    private func index(of id: ShouldIBuy.ID) throws -> Int {
        guard let index = self.summaries.firstIndex(where: { $0.shouldIBuy.id == id }) else {
            throw MockShouldIBuyDataSourceError.notFound(id: id)
        }

        return index
    }
}

// MARK: - 댓글 저장소가 쓰는 서버 흉내

extension MockShouldIBuyDataSource {

    /// 살까말까를 돌려준다. 댓글을 올릴 때 서버가 그 시점의 내 투표를 댓글에 붙이는 일을 흉내 낸다.
    func summary(id: ShouldIBuy.ID) throws -> ShouldIBuySummary {
        try self.summaries[self.index(of: id)]
    }

    /// 글의 공유 그룹. 댓글을 올릴 때 서버가 작성자의 그룹을 댓글에 붙이는 일을 흉내 낸다.
    func sharedGroups(id: ShouldIBuy.ID) -> [GroupSummary] {
        self.sharedGroups[id] ?? []
    }

    /// 댓글 수를 `difference`만큼 바꾼다. 서버가 댓글 수를 세는 일을 흉내 낸다. 0 밑으로는 내려가지 않는다.
    /// 예: 댓글을 올리면 `1`, 지우면 `-1`
    func changeCommentCount(id: ShouldIBuy.ID, by difference: Int) throws {
        let index = try self.index(of: id)
        let summary = self.summaries[index]
        self.replace(
            at: index,
            vote: summary.shouldIBuy.vote,
            myChoice: summary.myChoice,
            commentCount: max(summary.commentCount + difference, 0)
        )
    }
}

// MARK: - ShouldIBuyDataSource

extension MockShouldIBuyDataSource: ShouldIBuyDataSource {

    /// 투표 중인 글만 골라 돌려준다. 서버가 투표 중인 목록만 주는 일을 흉내 낸다.
    public func fetchSummaries() async throws -> [ShouldIBuySummary] {
        let now = Date()
        return self.summaries.filter { !$0.shouldIBuy.vote.isClosed(at: now) }
    }

    /// 없으면 오류를 던진다.
    public func fetchSummary(id: ShouldIBuy.ID) async throws -> ShouldIBuySummary {
        try self.summary(id: id)
    }

    /// 내 표를 고른 쪽으로 옮긴다. 투표 전이면 고른 쪽에 표를 더한다.
    public func vote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws -> ShouldIBuySummary {
        try self.updateMyChoice(id: id, to: choice)
    }

    /// 내 표를 뺀다. 투표 전이면 아무 일도 하지 않는다.
    public func cancelVote(id: ShouldIBuy.ID) async throws -> ShouldIBuySummary {
        try self.updateMyChoice(id: id, to: nil)
    }

    /// 결정을 남긴다. 이미 마감했으면 오류를 던진다.
    public func closeVote(id: ShouldIBuy.ID, decision: Vote.Decision) async throws -> ShouldIBuySummary {
        let index = try self.index(of: id)
        let summary = self.summaries[index]
        let vote = summary.shouldIBuy.vote
        guard !vote.isClosed(at: Date()) else {
            throw MockShouldIBuyDataSourceError.closed(id: id)
        }

        return self.replace(
            at: index,
            vote: Vote(kind: vote.kind, counts: vote.counts, closesAt: vote.closesAt, decision: decision),
            myChoice: summary.myChoice,
            commentCount: summary.commentCount
        )
    }

    /// 목록에서 지운다. 없으면 오류를 던진다.
    public func delete(id: ShouldIBuy.ID) async throws {
        let index = try self.index(of: id)
        self.summaries.remove(at: index)
    }
}

// MARK: - MockShouldIBuyDataSourceError

/// Mock이 서버 대신 던지는 오류.
enum MockShouldIBuyDataSourceError: Error {

    /// 없는 살까말까다.
    case notFound(id: ShouldIBuy.ID)

    /// 이미 마감한 살까말까다.
    case closed(id: ShouldIBuy.ID)
}

public extension MockShouldIBuyDataSource {

    /// 데모에서는 사진을 업로드하지 않고 목록에 저장한다.
    func create(_ submission: VoteSubmission) -> ShouldIBuySummary {
        func product(_ input: VoteSubmission.Product, id: Int64) -> Vote.Product {
            Vote.Product(id: id, name: input.name, price: input.price, imageURLs: [], link: input.link)
        }

        let kind: Vote.Kind = switch submission.products {
        case let .single(item): .single(product(item, id: 1))
        case let .comparison(a, b): .choice([product(a, id: 1), product(b, id: 2)])
        }
        let deadline = Date().addingTimeInterval(TimeInterval(submission.duration.rawValue * 3600))
        let post = ShouldIBuy(
            id: (self.summaries.map(\.shouldIBuy.id).max() ?? 0) + 1,
            author: SampleMember.me.profile,
            title: submission.title,
            content: submission.content,
            vote: Vote(kind: kind, counts: [:], closesAt: deadline, decision: nil)
        )
        let summary = ShouldIBuySummary(shouldIBuy: post, isMine: true, myChoice: nil, commentCount: 0)
        self.summaries.insert(summary, at: 0)
        return summary
    }
}
