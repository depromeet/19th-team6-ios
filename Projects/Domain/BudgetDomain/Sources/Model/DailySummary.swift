import Foundation

// MARK: - DailySummary

/// 하루의 지출·수입 합계와 목표 달성 여부.
public struct DailySummary: Sendable {

    /// 그날의 시작 시각(기기 시간대 기준 0시). 시각은 의미가 없고 날짜만 쓴다.
    public let date: Date

    /// 그날 지출 합계(원).
    public let expense: Int

    /// 그날 수입 합계(원). 지출 합계와 목표 판정에는 들어가지 않는다.
    public let income: Int

    /// 하루 목표를 지켰는지. 그 달 목표가 없으면 `nil`. 오늘·미래 날짜를 어떻게 보여 줄지는 화면이 정한다.
    public let isAchieved: Bool?

    /// 하루 요약을 만든다.
    public init(date: Date, expense: Int, income: Int, isAchieved: Bool?) {
        self.date = date
        self.expense = expense
        self.income = income
        self.isAchieved = isAchieved
    }
}
