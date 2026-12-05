// MARK: - MonthlyAchievement

/// 한 달의 목표와 날짜별 달성 결과. 캘린더 칸을 그리는 데 쓴다.
public struct MonthlyAchievement: Sendable {

    /// 그 달의 목표. 정하지 않은 달이면 `nil`.
    public let budget: MonthlyBudget?

    /// 1일부터 말일까지 하루씩. 내역이 없는 날도 합계 0으로 들어 있다.
    public let days: [DailyAchievement]

    /// 한 달 달성 결과를 만든다.
    public init(budget: MonthlyBudget?, days: [DailyAchievement]) {
        self.budget = budget
        self.days = days
    }
}
