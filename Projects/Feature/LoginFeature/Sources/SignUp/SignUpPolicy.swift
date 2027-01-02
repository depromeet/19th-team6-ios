import UserDomain

// MARK: - SignUpPolicy

/// 가입 화면에서 선택할 수 있는 범위다.
enum SignUpPolicy {

    /// 약관 전체 선택은 현재 화면에 표시된 항목에만 적용한다.
    static let displayedConsents = SignUpConsent.required.union([.marketing])
}
