import GroupDomain

/// 그룹 생성과 초대코드 입력 화면에서 쓰는 제한이다.
enum ChatEntryPolicy {

    /// 그룹 이름에 허용하는 최대 글자 수다.
    static let nameLimit = GroupSubmission.nameLimit

    /// 초대코드에서 구분자를 제외한 글자 수다.
    static let codeLength = 8

    /// 붙여넣은 코드에서 구분자를 제거한다. 예를 들어 save-4821은 SAVE4821이 된다.
    static func normalize(code: String) -> String {
        let ascii = code.lazy.filter { $0.isASCII && ($0.isLetter || $0.isNumber) }
        return String(ascii.prefix(self.codeLength)).uppercased()
    }
}
