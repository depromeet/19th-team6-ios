// MARK: - TextInputLimit

/// 입력한 글자를 최대 글자 수에 맞춘다.
public enum TextInputLimit {

    /// 이미 가득 찼으면 새 입력을 받지 않고 이전 값을 그대로 둔다.
    /// 예: 최대 3자일 때 `"가나단"`에 "ㅏ"를 넣은 `"가나다나"` → `"가나단"`
    ///
    /// 아직 자리가 남았으면 변경되지 않은 앞뒤 문자를 보존하고 새로 입력한 부분만 줄인다.
    /// 예: 최대 3자일 때 `"가나"` 가운데에 "다라"를 넣은 `"가다라나"` → `"가다나"`
    /// 이전 값이 이미 최대 글자 수를 넘었어도 결과는 넘지 않는다.
    public static func apply(_ value: String, previous: String, limit: Int) -> String {
        guard value.count > limit else { return value }
        guard previous.count != limit else { return previous }

        let prefixCount = zip(previous, value).prefix { $0 == $1 }.count
        let tail = previous.dropFirst(prefixCount).reversed()
        let suffixCount = min(zip(tail, value.reversed()).prefix { $0 == $1 }.count, limit)
        return String(value.prefix(limit - suffixCount)) + value.suffix(suffixCount)
    }
}
