import Combine
import Foundation
import Testing

import ShouldIBuyDomain
import UserDomain
@testable import ShouldIBuyDataProvider

// MARK: - PublishingShouldIBuyRepositoryTests

/// 조회하는 사이에 투표가 끝났을 때 어떤 글을 남기는지 확인한다.
struct PublishingShouldIBuyRepositoryTests {

    /// 목록과 상세 중 어느 조회가 늦게 도착하는지.
    enum Load: CaseIterable {

        case summaries
        case summary
    }

    @Test(arguments: Load.allCases)
    func staleResponseKeepsVotedSummary(_ load: Load) async throws {
        let result = try await Self.load(load, votingMeanwhile: true, received: .sample(buyCount: 5, myChoice: nil))

        #expect(result == .sample(buyCount: 7, myChoice: .buy))
    }

    @Test(arguments: Load.allCases)
    func responseAfterVoteReplacesSummary(_ load: Load) async throws {
        let received = ShouldIBuySummary.sample(buyCount: 8, myChoice: .buy)
        let result = try await Self.load(load, votingMeanwhile: true, received: received)

        #expect(result == received)
    }

    @Test(arguments: Load.allCases)
    func responseWithoutVoteReplacesSummary(_ load: Load) async throws {
        let received = ShouldIBuySummary.sample(buyCount: 6, myChoice: nil)
        let result = try await Self.load(load, votingMeanwhile: false, received: received)

        #expect(result == received)
    }

    /// '사' 5표인 글을 받아 둔 뒤 다시 조회하고, 응답이 오기 전에 투표를 끝낸다. 조회까지 끝난 뒤의 글을 돌려준다.
    /// 투표 응답은 그사이 다른 사람이 누른 표까지 더한 7표다.
    private static func load(
        _ load: Load,
        votingMeanwhile: Bool,
        received: ShouldIBuySummary
    ) async throws -> ShouldIBuySummary? {
        let dataSource = SuspendingShouldIBuyDataSource(
            initial: .sample(buyCount: 5, myChoice: nil),
            voted: .sample(buyCount: 7, myChoice: .buy)
        )
        let repository = PublishingShouldIBuyRepository(dataSource: dataSource)
        try await repository.loadSummaries()

        await dataSource.suspendNextFetch()
        let loading = Task {
            switch load {
            case .summaries: try await repository.loadSummaries()
            case .summary: try await repository.loadSummary(id: received.shouldIBuy.id)
            }
        }
        await dataSource.waitUntilFetchStarts()
        if votingMeanwhile {
            try await repository.vote(id: received.shouldIBuy.id, choice: .buy)
        }
        await dataSource.finishFetch(with: received)
        try await loading.value

        var result: ShouldIBuySummary?
        let cancellable = repository.summaryPublisher(id: received.shouldIBuy.id).sink { result = $0 }
        cancellable.cancel()
        return result
    }
}

// MARK: - SuspendingShouldIBuyDataSource

/// 조회 응답을 원하는 때에 돌려주는 가짜. 투표는 바로 끝난다.
private actor SuspendingShouldIBuyDataSource: ShouldIBuyDataSource {

    /// 붙잡지 않은 조회가 돌려주는 글.
    private let initial: ShouldIBuySummary

    /// 투표가 돌려주는 글.
    private let voted: ShouldIBuySummary

    /// 다음 조회를 붙잡을지.
    private var suspendsFetch = false

    /// 붙잡아 둔 조회. 없으면 `nil`이다.
    private var fetch: CheckedContinuation<ShouldIBuySummary, Never>?

    /// 조회가 붙잡히기를 기다리는 쪽. 없으면 `nil`이다.
    private var startWaiter: CheckedContinuation<Void, Never>?

    init(initial: ShouldIBuySummary, voted: ShouldIBuySummary) {
        self.initial = initial
        self.voted = voted
    }

    /// 다음 조회를 `finishFetch(with:)`까지 붙잡는다.
    func suspendNextFetch() {
        self.suspendsFetch = true
    }

    /// 조회가 붙잡힐 때까지 기다린다.
    func waitUntilFetchStarts() async {
        guard self.fetch == nil else { return }

        await withCheckedContinuation { self.startWaiter = $0 }
    }

    /// 붙잡아 둔 조회에 이 글을 돌려준다.
    func finishFetch(with summary: ShouldIBuySummary) {
        self.fetch?.resume(returning: summary)
        self.fetch = nil
    }

    func fetchSummaries() async throws -> [ShouldIBuySummary] {
        try await [self.fetchSummary(id: self.initial.shouldIBuy.id)]
    }

    func fetchSummary(id _: ShouldIBuy.ID) async throws -> ShouldIBuySummary {
        guard self.suspendsFetch else { return self.initial }

        self.suspendsFetch = false
        return await withCheckedContinuation { continuation in
            self.fetch = continuation
            self.startWaiter?.resume()
            self.startWaiter = nil
        }
    }

    func vote(id _: ShouldIBuy.ID, choice _: Vote.Choice) async throws -> ShouldIBuySummary {
        self.voted
    }

    func create(_: VoteSubmission) async throws -> ShouldIBuySummary {
        throw UnusedError()
    }

    func cancelVote(id _: ShouldIBuy.ID) async throws -> ShouldIBuySummary {
        throw UnusedError()
    }

    func closeVote(id _: ShouldIBuy.ID, decision _: Vote.Decision) async throws -> ShouldIBuySummary {
        throw UnusedError()
    }

    func delete(id _: ShouldIBuy.ID) async throws {
        throw UnusedError()
    }

    /// 이 테스트에서 쓰지 않는 동작을 불렀을 때의 오류.
    private struct UnusedError: Error {}
}

// MARK: - 샘플

private extension ShouldIBuySummary {

    /// '사' 득표 수와 내 선택만 다른 같은 글을 만든다.
    static func sample(buyCount: Int, myChoice: Vote.Choice?) -> ShouldIBuySummary {
        ShouldIBuySummary(
            shouldIBuy: ShouldIBuy(
                id: 1,
                author: UserProfile(id: 1, nickname: "작성자", imageURL: nil),
                title: "살까요?",
                content: nil,
                vote: Vote(
                    kind: .single(Vote.Product(id: 1, price: 1000, imageURLs: [], link: nil)),
                    counts: [.buy: buyCount],
                    closesAt: .distantFuture,
                    decision: nil
                )
            ),
            isMine: false,
            myChoice: myChoice,
            commentCount: 0
        )
    }
}
