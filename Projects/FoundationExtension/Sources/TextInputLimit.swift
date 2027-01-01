// MARK: - TextInputLimit

/// 입력한 글자를 최대 글자 수에 맞춘다.
public enum TextInputLimit {

    /// 변경되지 않은 앞뒤 문자를 보존하고 새로 입력한 부분만 줄인다.
    /// 예: 최대 3자일 때 `"가나다"` 가운데에 "라"를 넣은 `"가라나다"` → `"가나다"`
    public static func apply(_ value: String, previous: String, limit: Int) -> String {
        guard value.count > limit else { return value }
        let prefixCount = zip(previous, value).prefix { $0 == $1 }.count
        let tail = previous.dropFirst(prefixCount).reversed()
        let suffixCount = zip(tail, value.reversed()).prefix { $0 == $1 }.count
        return String(value.prefix(limit - suffixCount)) + value.suffix(suffixCount)
    }
}
