import Foundation

import UserDomain

// MARK: - SignUpPolicy

/// 가입 화면에서 선택하거나 입력할 수 있는 범위다.
enum SignUpPolicy {

    /// 약관 전체 선택은 현재 화면에 표시된 항목에만 적용한다.
    static let displayedConsents = SignUpConsent.required.union([.marketing])
    /// 그룹에 표시할 이름의 최대 길이다.
    static let nameLimit = 10
    /// 입력할 수 있는 글자. 한글과 영문, 숫자만 허용한다. "ㅎㅎ"처럼 자음이나 모음만 있어도 된다.
    /// 천지인 키보드로 모음을 완성하는 동안에는 `composingDots`도 오류로 보지 않는다.
    static let allowedCharacters = CharacterSet(charactersIn: "가" ... "힣")
        .union(CharacterSet(charactersIn: "ㄱ" ... "ㅣ"))
        .union(CharacterSet(charactersIn: "a" ... "z"))
        .union(CharacterSet(charactersIn: "A" ... "Z"))
        .union(CharacterSet(charactersIn: "0" ... "9"))
        .union(composingDots)
    /// 천지인 키보드로 모음을 완성하기 전에 나타나는 점. 서버가 받지 않아 이름에 남아 있으면 제출할 수 없다.
    static let composingDots = CharacterSet(charactersIn: "\u{318D}\u{11A2}")
}
