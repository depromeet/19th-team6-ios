import Foundation

// MARK: - DailySummary

/// 하루 동안 쓴 돈과 번 돈의 합계.
public struct DailySummary: Sendable {

    /// 그날의 시작 시각(기기 시간대 기준 0시). 시각은 의미가 없고 날짜만 쓴다.
    public let date: Date

    /// 그날 지출 합계(원).
    public let expense: Int

    /// 그날 수입 합계(원).
    public let income: Int

    /// 하루 합계를 만든다.
    public init(date: Date, expense: Int, income: Int) {
        self.date = date
        self.expense = expense
        self.income = income
    }
}
