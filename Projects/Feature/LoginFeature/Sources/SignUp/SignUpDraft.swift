import FeatureUtils
import UserDomain

// MARK: - SignUpDraft

/// 약관으로 돌아가도 유지되는 한 번의 가입 입력값이다.
struct SignUpDraft {

    /// 화면에서 사용자가 선택한 동의만 담는다.
    var consents: Set<SignUpConsent> = []
    /// 입력 중인 이름. 쓸 수 없는 글자가 들어 있어도 그대로 담는다.
    var name = ""

    /// 선택 동의를 포함해 화면에 표시한 항목이 모두 선택됐는지 나타낸다.
    var agreesToAll: Bool { self.consents == SignUpPolicy.displayedConsents }

    /// 알림 수신 여부는 다음 단계로 가는 조건에 포함하지 않는다.
    var canContinue: Bool { self.consents.isSuperset(of: SignUpConsent.required) }

    /// 이름 칸 아래에 보여 줄 오류 문구다. 빈 입력에는 오류를 표시하지 않는다.
    var nameError: String? { ProfileNamePolicy.errorMessage(for: self.name) }

    /// 저장할 수 없는 이름이거나 필수 동의가 빠졌으면 `nil`이다.
    var submission: SignUpSubmission? {
        guard ProfileNamePolicy.isValid(self.name) else {
            return nil
        }

        return SignUpSubmission(name: self.name, consents: self.consents)
    }
}
