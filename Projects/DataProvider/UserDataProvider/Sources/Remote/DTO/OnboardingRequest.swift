import UserDomain

// MARK: - OnboardingRequest

/// `POST /api/v1/members/me/onboarding`의 바디. 회원이 선택한 항목을 서버 필드에 대응시킨다.
struct OnboardingRequest: Encodable, Sendable {

    /// 그룹 프로필에 표시할 이름이다.
    let nickname: String
    /// 가입 가능한 연령인지 확인한 값이다.
    let agreeAge14: Bool
    /// 이용약관 동의 여부다.
    let agreeTerms: Bool
    /// 이벤트 알림 수신 동의 여부다.
    let agreeMarketing: Bool

    /// 선택하지 않은 항목은 false로 보낸다.
    init(_ submission: SignUpSubmission) {
        self.nickname = submission.name
        self.agreeAge14 = submission.consents.contains(.age)
        self.agreeTerms = submission.consents.contains(.terms)
        self.agreeMarketing = submission.consents.contains(.marketing)
    }
}
