import Combine
import Foundation

/// 살까말까 목록을 구독하게 하고, 받아 오기와 투표, 바꾸기, 취소를 받는 저장소 규약.
public protocol ShouldIBuyRepository: Sendable {

    /// 투표 중인 살까말까 목록을 구독한다.
    func summariesPublisher() -> AnyPublisher<[ShouldIBuySummary], Never>

    /// 투표 중인 살까말까 목록을 받아 온다. 결과는 구독으로 받는다.
    func loadSummaries() async throws

    /// 살까말까 하나를 구독한다. 목록에 없으면 `nil`을 받는다.
    func summaryPublisher(id: ShouldIBuy.ID) -> AnyPublisher<ShouldIBuySummary?, Never>

    /// 살까말까 하나를 다시 받아 온다. 결과는 구독으로 받는다.
    func refreshSummary(id: ShouldIBuy.ID) async throws

    /// 투표하지 않은 살까말까에 투표한다. 결과는 구독으로 받는다.
    func vote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws

    /// 내 투표를 다른 선택지로 바꾼다. 결과는 구독으로 받는다.
    func changeVote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws

    /// 내 투표가 취소하려는 선택지와 같을 때만 취소한다. 결과는 구독으로 받는다.
    func cancelVote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws
}
