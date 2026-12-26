import Combine
import Foundation

/// 살까말까를 구독하고, 투표, 마감, 삭제하는 저장소 규약.
/// 투표, 취소, 마감, 삭제가 성공하면 바뀐 결과를 구독에 바로 내보낸다. 부르는 쪽은 다시 받아 오지 않아도 된다.
public protocol ShouldIBuyRepository: Sendable {

    /// 투표 중인 살까말까 목록을 구독한다.
    /// 목록을 받기 전에는 아무것도 내보내지 않는다. 빈 배열은 받았는데 글이 없다는 뜻이다.
    func summariesPublisher() -> AnyPublisher<[ShouldIBuySummary], Never>

    /// 투표 중인 살까말까 목록을 받아 온다.
    func loadSummaries() async throws

    /// 살까말까 하나를 구독한다.
    func summaryPublisher(id: ShouldIBuy.ID) -> AnyPublisher<ShouldIBuySummary, Never>

    /// 살까말까 하나만 받아 온다. 목록 전체는 다시 받아 오지 않는다.
    /// 받아 온 값은 구독 중인 목록에도 반영된다.
    func loadSummary(id: ShouldIBuy.ID) async throws

    /// 내 투표를 이 선택지로 한다. 이미 다른 쪽에 투표했으면 바꾸고, 같은 쪽이면 그대로다.
    func vote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws

    /// 내 투표를 취소한다. 투표하지 않았으면 그대로다.
    func cancelVote(id: ShouldIBuy.ID) async throws

    /// 작성자의 결정을 남기며 투표를 지금 마감한다.
    func closeVote(id: ShouldIBuy.ID, decision: Vote.Decision) async throws

    /// 살까말까를 지운다.
    func delete(id: ShouldIBuy.ID) async throws
}
