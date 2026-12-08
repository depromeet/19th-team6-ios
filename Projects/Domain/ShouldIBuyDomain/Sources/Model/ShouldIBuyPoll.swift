import Foundation

// MARK: - ShouldIBuyPoll

/// 등록 조건을 충족한 구매 고민 투표입니다.
public struct ShouldIBuyPoll {

    /// 공개할 투표 제목입니다.
    public let pollTitle: String

    /// 구매를 고민하는 이유입니다.
    public let pollDescription: String

    /// 투표 유형을 결정하는 상품 구성입니다.
    public let pollProducts: ShouldIBuyPollProducts

    /// 투표를 등록한 시각입니다.
    public let registeredAt: Date

    /// 투표가 마감되는 시각입니다.
    public let closesAt: Date

    /// 투표가 공개되는 대상입니다.
    public let pollAudiences: [ShouldIBuyPollAudience]

    // 이런 검증은 유즈케이스에서 해도 될듯?
    /// 투표 등록 규칙을 검증하고 등록 시각을 기준으로 마감을 계산합니다.
    init(
        pollTitle: String,
        pollDescription: String,
        pollProducts: ShouldIBuyPollProducts,
        registeredAt: Date,
        votingPeriodInSeconds: TimeInterval,
        pollAudiences: [ShouldIBuyPollAudience]
    ) throws {
        let normalizedPollTitle = pollTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedPollTitle.isEmpty else {
            throw ShouldIBuyPollRegistrationError.missingPollTitle
        }
        guard votingPeriodInSeconds.isFinite, votingPeriodInSeconds > 0 else {
            throw ShouldIBuyPollRegistrationError.invalidVotingPeriod
        }
        let closesAt = registeredAt.addingTimeInterval(votingPeriodInSeconds)
        guard closesAt.timeIntervalSinceReferenceDate.isFinite, closesAt > registeredAt else {
            throw ShouldIBuyPollRegistrationError.invalidVotingPeriod
        }
        guard !pollAudiences.isEmpty, pollAudiences.allSatisfy(\.hasRequiredIdentifier) else {
            throw ShouldIBuyPollRegistrationError.invalidPollAudience
        }
        for shouldIBuyProduct in pollProducts.orderedProducts {
            try shouldIBuyProduct.validateForPollRegistration()
        }

        self.pollTitle = normalizedPollTitle
        self.pollDescription = pollDescription
        self.pollProducts = pollProducts
        self.registeredAt = registeredAt
        self.closesAt = closesAt
        self.pollAudiences = pollAudiences
    }
}

// MARK: - Sendable

extension ShouldIBuyPoll: Sendable {}
