import Foundation

/// 살까말까 글 데이터를 가져오고, 투표 · 바꾸기 · 취소를 받는 저장소 규약.
public protocol ShouldIBuyPostRepository: Sendable {

    /// 투표 중인 글을 가져온다.
    func fetchVotingPosts() async throws -> [ShouldIBuyPost]

    /// 투표하지 않은 글에 투표한다.
    /// - Returns: 투표가 반영된 투표 현황.
    func vote(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice) async throws -> VoteStatus

    /// 내 투표를 다른 선택지로 바꾼다.
    /// - Returns: 바꾸기가 반영된 투표 현황.
    func changeVote(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice) async throws -> VoteStatus

    /// 글 하나에 한 내 투표를 취소한다.
    /// - Returns: 취소가 반영된 투표 현황.
    func cancelVote(postID: ShouldIBuyPost.ID) async throws -> VoteStatus
}
