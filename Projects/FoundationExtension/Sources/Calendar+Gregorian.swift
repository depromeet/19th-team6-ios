import Foundation

// MARK: - Calendar + Gregorian

public extension Calendar {

    /// 앱이 날짜를 계산할 때 쓰는 서기 달력. 시간대는 기기 것을 쓴다.
    /// `Calendar.current`는 기기 달력을 따라서 2026년이 불교력이면 2569년, 일본력이면 8년이 되므로 대신 이 값을 쓴다.
    ///
    /// ```swift
    /// let year = Calendar.gregorian.component(.year, from: date)
    /// ```
    static let gregorian = Calendar(identifier: .gregorian)
}
