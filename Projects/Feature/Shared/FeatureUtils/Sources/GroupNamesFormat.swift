import Foundation

// MARK: - GroupNamesFormat

/// 여러 그룹 이름을 화면에 보여 줄 한 줄로 만든다. 그룹을 "외 N개"로 줄여 보여 주는 화면이 같은 표기를 쓴다.
///
/// ```swift
/// GroupNamesFormat.text(names: ["우리의 절약방", "자취생 모임", "디프만"]) // "우리의 절약방 외 2개"
/// ```
public enum GroupNamesFormat {

    /// 맨 앞 이름을 대표로 보여 주고, 둘 이상이면 나머지 개수를 붙인다.
    /// 예: `["A"]` → `A`, `["A", "B", "C"]` → `A 외 2개`. 비어 있으면 `nil`이다.
    public static func text(names: [String]) -> String? {
        guard let first = names.first else { return nil }

        let otherCount = names.count - 1
        return otherCount > 0 ? "\(first) 외 \(otherCount)개" : first
    }
}
