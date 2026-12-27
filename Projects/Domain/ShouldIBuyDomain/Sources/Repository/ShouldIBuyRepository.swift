import Combine
import Foundation

/// 살까말까를 구독하고 투표하는 저장소 규약.
/// 투표, 취소가 성공하면 바뀐 결과를 구독에 바로 내보낸다. 부르는 쪽은 다시 받아 오지 않아도 된다.
public protocol ShouldIBuyRepository: Sendable {

    /// 투표 중인 살까말까 목록을 구독한다.
    /// 목록을 받기 전에는 아무것도 내보내지 않는다. 빈 배열은 받았는데 글이 없다는 뜻이다.
    func summariesPublisher() -> AnyPublisher<[ShouldIBuySummary], Never>

    /// 투표 중인 살까말까 목록을 받아 온다.
    func loadSummaries() async throws

    /// 내 투표를 이 선택지로 한다. 이미 다른 쪽에 투표했으면 바꾸고, 같은 쪽이면 그대로다.
    func vote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws

    /// 내 투표를 취소한다. 투표하지 않았으면 그대로다.
    func cancelVote(id: ShouldIBuy.ID) async throws
}
