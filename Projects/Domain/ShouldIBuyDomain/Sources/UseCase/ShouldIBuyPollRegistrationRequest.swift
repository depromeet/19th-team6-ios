import Foundation

// MARK: - ShouldIBuyPollRegistrationRequest

/// 구매 고민 투표를 등록하기 위해 호출자가 전달하는 값입니다.
public struct ShouldIBuyPollRegistrationRequest {

    /// 호출자가 입력한 투표 제목입니다.
    public let pollTitle: String

    /// 구매를 고민하는 이유입니다.
    public let pollDescription: String

    /// 투표 유형을 결정하는 상품 구성입니다.
    public let pollProducts: ShouldIBuyPollProducts

    /// 등록부터 마감까지의 시간입니다. 단위는 초입니다.
    public let votingPeriodInSeconds: TimeInterval

    /// 투표를 공개할 대상입니다.
    public let pollAudiences: [ShouldIBuyPollAudience]

    /// 구매 고민 투표의 등록 요청을 만듭니다.
    public init(
        pollTitle: String,
        pollDescription: String,
        pollProducts: ShouldIBuyPollProducts,
        votingPeriodInSeconds: TimeInterval,
        pollAudiences: [ShouldIBuyPollAudience]
    ) {
        self.pollTitle = pollTitle
        self.pollDescription = pollDescription
        self.pollProducts = pollProducts
        self.votingPeriodInSeconds = votingPeriodInSeconds
        self.pollAudiences = pollAudiences
    }
}

// MARK: - Sendable

extension ShouldIBuyPollRegistrationRequest: Sendable {}
