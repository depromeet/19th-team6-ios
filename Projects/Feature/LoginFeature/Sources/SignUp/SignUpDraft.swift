import Foundation

import UserDomain

// MARK: - SignUpDraft

/// 약관으로 돌아가도 유지되는 한 번의 가입 입력값이다.
struct SignUpDraft {

    /// 화면에서 사용자가 선택한 동의만 담는다.
    var consents: Set<SignUpConsent> = []
    /// 조합 중인 글자와 초과 입력을 보존한다.
    var name = ""

    /// 선택 동의를 포함해 화면에 표시한 항목이 모두 선택됐는지 나타낸다.
    var agreesToAll: Bool { self.consents == SignUpPolicy.displayedConsents }

    /// 알림 수신 여부는 다음 단계로 가는 조건에 포함하지 않는다.
    var canContinue: Bool { self.consents.isSuperset(of: SignUpConsent.required) }

    /// 글자 수를 먼저 확인하고 빈 입력에는 오류를 표시하지 않는다.
    var nameError: String? {
        if self.name.count > SignUpPolicy.nameLimit {
            return "프로필 이름은 \(SignUpPolicy.nameLimit)자 이내로 작성해주세요"
        }
        if !self.name.unicodeScalars.allSatisfy(SignUpPolicy.allowedCharacters.contains) {
            return "프로필 이름은 한글, 영어, 숫자만 가능해요"
        }
        return nil
    }

    /// 형식 오류나 빈 이름이 있거나 모음을 완성하지 않은 점이 남아 있으면 제출할 수 없다. 예: "뭉ㆍ" → `nil`
    var submission: SignUpSubmission? {
        let hasComposingDot = self.name.unicodeScalars.contains(where: SignUpPolicy.composingDots.contains)
        guard self.nameError == nil, !hasComposingDot else {
            return nil
        }

        return SignUpSubmission(name: self.name, consents: self.consents)
    }
}
