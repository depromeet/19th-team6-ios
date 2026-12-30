import Foundation

// MARK: - RemainingTimeFormat

/// 마감까지 남은 시간을 화면에 보여 줄 문자열로 만든다. 살까말까를 보여 주는 화면이 같은 표기를 쓴다.
///
/// ```swift
/// RemainingTimeFormat.text(until: closesAt) // "3시간 남음"
/// ```
public enum RemainingTimeFormat {

    /// 마감까지 남은 시간. 59분까지는 분, 24시간 미만은 시간, 그 이상은 일 단위로 올림해서 보여 준다.
    /// 예: 2시간 10분 → `3시간 남음`, 25시간 → `2일 남음`. 이미 마감했으면 `nil`이다.
    public static func text(until closesAt: Date, now: Date = .now) -> String? {
        let minutes = Int((closesAt.timeIntervalSince(now) / 60).rounded(.up))
        guard minutes > 0 else { return nil }

        // 올림 나눗셈: (분 + 단위 - 1) / 단위
        switch minutes {
        case ..<60: return "\(minutes)분 남음"
        case ..<1440: return "\((minutes + 59) / 60)시간 남음"
        default: return "\((minutes + 1439) / 1440)일 남음"
        }
    }
}
