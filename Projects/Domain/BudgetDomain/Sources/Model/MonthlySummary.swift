// MARK: - MonthlySummary

/// 한 달 동안의 날짜별 지출·수입 합계와 목표 달성 여부. 캘린더 칸을 그리는 데 쓴다.
public struct MonthlySummary: Sendable {

    /// 그 달의 목표. 정하지 않은 달이면 `nil`.
    public let budget: MonthlyBudget?

    /// 1일부터 말일까지 하루씩. 내역이 없는 날도 합계 0으로 들어 있다.
    public let days: [DailySummary]

    /// 한 달 요약을 만든다.
    public init(budget: MonthlyBudget?, days: [DailySummary]) {
        self.budget = budget
        self.days = days
    }
}
