// MARK: - SignUpConsent

/// 사용자가 직접 선택한 항목이다. 처리방침 열람은 동의에 포함하지 않는다.
public enum SignUpConsent: Sendable, Hashable {

    /// 만 14세 이상임을 확인했다.
    case age
    /// 서비스 이용약관에 동의했다.
    case terms
    /// 이벤트 알림을 신청했다.
    case marketing

    /// 약관 단계와 가입 정보 생성에서 함께 확인하는 필수 동의 항목이다.
    public static let required: Set<SignUpConsent> = [.age, .terms]
}

// MARK: - SignUpSubmission

/// 신규 회원이 등록할 이름과 명시적으로 동의한 항목이다.
public struct SignUpSubmission: Sendable {

    /// 그룹에 표시할 이름이다.
    public let name: String
    /// 가입 시 선택한 항목만 담는다.
    public let consents: Set<SignUpConsent>

    /// 이름과 기본 가입 요건이 갖춰진 경우에만 제출할 수 있다.
    public init?(name: String, consents: Set<SignUpConsent>) {
        guard !name.isEmpty, consents.isSuperset(of: SignUpConsent.required) else {
            return nil
        }

        self.name = name
        self.consents = consents
    }
}
