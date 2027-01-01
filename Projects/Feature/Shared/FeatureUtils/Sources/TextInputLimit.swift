public enum TextInputLimit {

    /// 변경되지 않은 앞뒤 문자를 보존하고 새로 입력한 부분만 줄인다.
    public static func apply(_ value: String, previous: String, limit: Int) -> String {
        guard value.count > limit else { return value }
        let prefixCount = zip(previous, value).prefix { $0 == $1 }.count
        let tail = previous.dropFirst(prefixCount).reversed()
        let suffixCount = zip(tail, value.reversed()).prefix { $0 == $1 }.count
        return String(value.prefix(limit - suffixCount)) + value.suffix(suffixCount)
    }
}
