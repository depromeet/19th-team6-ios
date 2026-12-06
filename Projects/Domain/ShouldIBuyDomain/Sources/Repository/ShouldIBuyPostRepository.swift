import Foundation

/// 살까말까 글 데이터를 가져오고, 투표와 취소를 받는 저장소 규약.
public protocol ShouldIBuyPostRepository: Sendable {

    /// 투표 중인 글을 가져온다.
    func fetchVotingPosts() async throws -> [ShouldIBuyPost]

    /// 글 하나의 선택지에 내 투표를 한다. 이미 다른 쪽에 투표했으면 고른 쪽으로 바꾼다.
    /// - Returns: 투표가 반영된 득표 정보.
    func vote(postID: String, choice: VoteTally.Choice) async throws -> VoteTally

    /// 글 하나에 한 내 투표를 취소한다.
    /// - Returns: 취소가 반영된 득표 정보.
    func cancelVote(postID: String) async throws -> VoteTally
}
