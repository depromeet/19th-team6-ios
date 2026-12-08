// MARK: - ShouldIBuyPollRegistrationError

/// 구매 고민 투표의 등록 조건을 충족하지 못한 이유입니다.
public enum ShouldIBuyPollRegistrationError {

    /// 투표 제목이 비어 있습니다.
    case missingPollTitle

    /// 투표 기간으로 유효한 미래 마감 시각을 만들 수 없습니다.
    case invalidVotingPeriod

    /// 유효한 투표 공개 대상을 지정해야 합니다.
    case invalidPollAudience

    /// 상품 가격으로 음수를 입력했습니다.
    case negativeProductPrice

    /// 상품 링크의 주소 형식이 유효하지 않습니다.
    case invalidProductURL
}

// MARK: - Error

extension ShouldIBuyPollRegistrationError: Error {}
