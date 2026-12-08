import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyPollRepository

/// 앱 실행 중 등록한 구매 고민 투표를 보관합니다.
public actor InMemoryShouldIBuyPollRepository {

    /// 등록 순서로 보관한 구매 고민 투표입니다.
    private var shouldIBuyPolls: [ShouldIBuyPoll] = []

    /// 비어 있는 인메모리 저장소를 만듭니다.
    public init() {}

    /// 현재까지 등록한 구매 고민 투표를 조회합니다.
    public func registeredPolls() -> [ShouldIBuyPoll] {
        self.shouldIBuyPolls
    }
}

// MARK: - ShouldIBuyPollRepository

extension InMemoryShouldIBuyPollRepository: ShouldIBuyPollRepository {

    /// 등록이 확정된 투표를 보관합니다.
    public func save(_ shouldIBuyPoll: ShouldIBuyPoll) {
        self.shouldIBuyPolls.append(shouldIBuyPoll)
    }
}
