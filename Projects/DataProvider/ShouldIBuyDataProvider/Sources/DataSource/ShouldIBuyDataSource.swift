import ShouldIBuyDomain

// MARK: - ShouldIBuyDataSource

/// 살까말까를 가져오고 저장하는 규약. 결과를 돌려주기만 하고, 구독한 곳에 알리는 일은 `PublishingShouldIBuyRepository`가 맡는다.
public protocol ShouldIBuyDataSource: Sendable {

    /// 투표 중인 살까말까 목록을 가져온다.
    func fetchSummaries() async throws -> [ShouldIBuySummary]

    /// 등록이 완료된 글을 돌려준다.
    func create(_ submission: VoteSubmission) async throws -> ShouldIBuySummary

    /// 살까말까 하나를 가져온다. 마감한 글도 가져온다.
    func fetchSummary(id: ShouldIBuy.ID) async throws -> ShouldIBuySummary

    /// 내 투표를 이 선택지로 하고, 바뀐 글을 돌려준다.
    func vote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws -> ShouldIBuySummary

    /// 내 투표를 취소하고, 바뀐 글을 돌려준다.
    func cancelVote(id: ShouldIBuy.ID) async throws -> ShouldIBuySummary

    /// 결정을 남기며 투표를 마감하고, 바뀐 글을 돌려준다.
    func closeVote(id: ShouldIBuy.ID, decision: Vote.Decision) async throws -> ShouldIBuySummary

    /// 살까말까를 지운다.
    func delete(id: ShouldIBuy.ID) async throws
}
