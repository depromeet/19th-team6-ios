/// 등록이 확정된 구매 고민 투표를 저장하는 계약입니다.
public protocol ShouldIBuyPollRepository: Sendable {

    /// 투표를 선택한 공개 대상과 함께 저장합니다.
    func save(_ shouldIBuyPoll: ShouldIBuyPoll) async throws
}
