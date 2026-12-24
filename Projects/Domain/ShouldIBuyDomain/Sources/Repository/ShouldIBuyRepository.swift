import Combine
import Foundation

/// 살까말까를 구독하고, 투표, 마감, 삭제하는 저장소 규약.
public protocol ShouldIBuyRepository: Sendable {

    /// 투표 중인 살까말까 목록을 구독한다.
    func summariesPublisher() -> AnyPublisher<[ShouldIBuySummary], Never>

    /// 투표 중인 살까말까 목록을 받아 온다.
    func loadSummaries() async throws

    /// 살까말까 하나를 구독한다.
    func summaryPublisher(id: ShouldIBuy.ID) -> AnyPublisher<ShouldIBuySummary, Never>

    /// 살까말까 하나만 받아 온다. 목록 전체는 다시 받아 오지 않는다.
    /// 목록에 없는 공유 그룹도 함께 받는다. 받아 온 값은 구독 중인 목록에도 반영된다.
    func loadSummary(id: ShouldIBuy.ID) async throws

    /// 투표하지 않은 살까말까에 투표한다.
    func vote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws

    /// 내 투표를 다른 선택지로 바꾼다.
    func changeVote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws

    /// 내 투표가 취소하려는 선택지와 같을 때만 취소한다.
    func cancelVote(id: ShouldIBuy.ID, choice: Vote.Choice) async throws

    /// 작성자의 결정을 남기며 투표를 지금 마감한다.
    func closeVote(id: ShouldIBuy.ID, decision: Vote.Decision) async throws

    /// 살까말까를 지운다.
    func delete(id: ShouldIBuy.ID) async throws
}
