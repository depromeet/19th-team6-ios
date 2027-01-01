import Foundation

// MARK: - ProfileNamePolicy

/// 그룹 친구들에게 보이는 프로필 이름의 규칙과 오류 문구. 회원가입과 마이의 프로필 수정이 같이 쓴다.
///
/// ```swift
/// ProfileNamePolicy.errorMessage(for: "뭉치!") // "프로필 이름은 한글, 영어, 숫자만 가능해요"
/// ProfileNamePolicy.isValid("뭉치") // true
/// ```
public enum ProfileNamePolicy {

    /// 이름의 최대 글자 수.
    public static let limit = 10

    /// 입력할 수 있는 글자. 한글과 영문, 숫자만 허용한다. "ㅎㅎ"처럼 자음이나 모음만 있어도 된다.
    /// 천지인 키보드로 모음을 완성하는 동안에는 `composingDots`도 오류로 보지 않는다.
    private static let allowedCharacters = CharacterSet(charactersIn: "가" ... "힣")
        .union(CharacterSet(charactersIn: "ㄱ" ... "ㅣ"))
        .union(CharacterSet(charactersIn: "a" ... "z"))
        .union(CharacterSet(charactersIn: "A" ... "Z"))
        .union(CharacterSet(charactersIn: "0" ... "9"))
        .union(composingDots)

    /// 천지인 키보드로 모음을 완성하기 전에 나타나는 점. 서버가 받지 않아 이름에 남아 있으면 저장할 수 없다.
    private static let composingDots = CharacterSet(charactersIn: "\u{318D}\u{11A2}")
}

// MARK: - 검증

public extension ProfileNamePolicy {

    /// 입력 중에 보여 줄 오류 문구. 글자 수를 먼저 확인하고, 오류가 없거나 비어 있으면 `nil`이다.
    static func errorMessage(for name: String) -> String? {
        if name.count > self.limit {
            return "프로필 이름은 \(self.limit)자 이내로 작성해주세요"
        }
        if !name.unicodeScalars.allSatisfy(self.allowedCharacters.contains) {
            return "프로필 이름은 한글, 영어, 숫자만 가능해요"
        }
        return nil
    }

    /// 저장할 수 있는 이름인지. 비어 있거나 오류가 있거나 모음을 완성하지 않은 점이 남아 있으면 `false`다. 예: "뭉ㆍ" → `false`
    static func isValid(_ name: String) -> Bool {
        !name.isEmpty
            && self.errorMessage(for: name) == nil
            && !name.unicodeScalars.contains(where: self.composingDots.contains)
    }
}
