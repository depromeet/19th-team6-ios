import Foundation

// MARK: - String + Clear

public extension String {

    /// 문자열을 빈 문자열로 만든다. 입력창을 비울 때 쓴다.
    ///
    /// ```swift
    /// var text = "안녕"
    /// text.clear() // ""
    /// ```
    mutating func clear() {
        self = ""
    }
}
