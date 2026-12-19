import Foundation

/// 살까말까 글 데이터를 가져오고, 투표 · 바꾸기 · 취소를 받는 저장소 규약.
public protocol ShouldIBuyPostRepository: Sendable {

    /// 등록한 글을 그룹 홈 카드로 돌려준다.
    func create(_ submission: VoteSubmission) async throws -> ShouldIBuyPost

    /// 투표 중인 글을 가져온다.
    func fetchVotingPosts() async throws -> [ShouldIBuyPost]

    /// 투표하지 않은 글에 투표한다.
    func vote(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice) async throws -> VoteStatus

    /// 내 투표를 다른 선택지로 바꾼다.
    func changeVote(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice) async throws -> VoteStatus

    /// 내 투표가 취소하려는 선택지와 같을 때만 취소한다.
    func cancelVote(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice) async throws -> VoteStatus
}
