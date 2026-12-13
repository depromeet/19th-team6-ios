import Foundation

// MARK: - Array + Looping

public extension Array {

    /// 끝과 처음이 이어진다고 보고, 범위 밖 인덱스를 배열 안의 인덱스로 돌린다.
    /// 음수는 뒤에서부터 센다(`-1`은 마지막). 배열이 비어 있으면 `nil`.
    ///
    /// ```swift
    /// [10, 20, 30].loopedIndex(4) // 1
    /// [10, 20, 30].loopedIndex(-1) // 2
    /// ```
    func loopedIndex(_ index: Int) -> Int? {
        guard !self.isEmpty else { return nil }

        let remainder = index % self.count
        return remainder < 0 ? remainder + self.count : remainder
    }
}
