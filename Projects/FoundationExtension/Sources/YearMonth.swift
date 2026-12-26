import Foundation

// MARK: - YearMonth

/// 연도와 달의 묶음. 달마다 받아 둔 데이터를 구분하는 키로 쓴다.
///
/// ```swift
/// var transactionsByMonth: [YearMonth: [Transaction]] = [:]
/// transactionsByMonth[YearMonth(year: 2026, month: 12)]
/// ```
public struct YearMonth: Hashable, Sendable {

    /// 서기 연도.
    public let year: Int

    /// 달(1~12).
    public let month: Int

    /// 연도와 달로 만든다.
    public init(year: Int, month: Int) {
        self.year = year
        self.month = month
    }

    /// `date`가 속한 연월을 만든다.
    /// 예: 2026년 12월 18일 → 2026년 12월
    public init(containing date: Date) {
        self.init(
            year: Calendar.gregorian.component(.year, from: date),
            month: Calendar.gregorian.component(.month, from: date)
        )
    }

    /// 그 달 1일 0시. 연월로 날짜를 만들 수 없으면 `nil`.
    public var firstDay: Date? {
        Calendar.gregorian.dateInterval(year: self.year, month: self.month)?.start
    }
}
