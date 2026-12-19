import Foundation

/// 투표 등록 시점부터 허용하는 기간이다.
public enum VoteDuration: Int, CaseIterable, Sendable {

    case week = 168
    case threeDays = 72
    case oneDay = 24
    case halfDay = 12
    case sixHours = 6

    /// 등록 시각에 선택한 시간을 더한다. 예를 들어 24시간은 다음 날 같은 UTC 시각이다.
    func closingDate(from start: Date) -> Date {
        start.addingTimeInterval(TimeInterval(self.rawValue) * 3600)
    }
}
