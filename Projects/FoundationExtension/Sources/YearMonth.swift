import Foundation

// MARK: - YearMonth

/// 연도와 달의 묶음. 어느 달인지 주고받거나, 달마다 받아 둔 데이터를 구분하는 키로 쓴다.
/// 날짜에서만 만들 수 있어 13월처럼 없는 달은 생기지 않는다.
///
/// ```swift
/// var transactionsByMonth: [YearMonth: [Transaction]] = [:]
/// transactionsByMonth[YearMonth(containing: date)]
/// ```
public struct YearMonth: Hashable, Sendable {

    /// 서기 연도.
    public let year: Int

    /// 달(1~12).
    public let month: Int

    /// `date`가 속한 연월을 만든다.
    /// 예: 2026년 12월 18일 → 2026년 12월
    public init(containing date: Date) {
        self.year = Calendar.gregorian.component(.year, from: date)
        self.month = Calendar.gregorian.component(.month, from: date)
    }

    /// 그 달 1일 0시.
    public var firstDay: Date {
        guard let day = Calendar.gregorian.date(from: DateComponents(year: self.year, month: self.month, day: 1)) else {
            preconditionFailure("연월로 날짜를 만들 수 없습니다: \(self.year)년 \(self.month)월")
        }

        return day
    }

    /// 그 달의 일수(28~31).
    public var numberOfDays: Int {
        guard let days = Calendar.gregorian.range(of: .day, in: .month, for: self.firstDay) else {
            preconditionFailure("일수를 구할 수 없습니다: \(self.year)년 \(self.month)월")
        }

        return days.count
    }
}
