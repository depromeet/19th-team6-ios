import Combine
import Foundation

/// 살까말까 글 데이터를 구독하게 하고, 투표 · 바꾸기 · 취소를 받는 저장소 규약.
/// 글 목록은 저장소가 하나만 들고 있고, 투표 결과는 구독으로 받는다.
public protocol ShouldIBuyPostRepository: Sendable {

    /// 투표 중인 글 목록을 구독한다. 구독하는 순간 지금 목록을 받고, 글이 바뀔 때마다 바뀐 목록을 받는다.
    func postsPublisher() -> AnyPublisher<[ShouldIBuyPost], Never>

    /// 글 하나를 구독한다. 목록에서 그 글만 골라 주고, 같은 글이면 다시 주지 않는다. 목록에 글이 없으면 `nil`을 준다.
    func postPublisher(postID: ShouldIBuyPost.ID) -> AnyPublisher<ShouldIBuyPost?, Never>

    /// 투표하지 않은 글에 투표한다. 결과는 구독으로 받는다.
    func vote(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice) async throws

    /// 내 투표를 다른 선택지로 바꾼다. 결과는 구독으로 받는다.
    func changeVote(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice) async throws

    /// 내 투표가 취소하려는 선택지와 같을 때만 취소한다. 결과는 구독으로 받는다.
    func cancelVote(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice) async throws
}
