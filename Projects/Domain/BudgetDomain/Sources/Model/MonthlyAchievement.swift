// MARK: - MonthlyAchievement

/// 한 달의 목표와 기록이 있는 날의 달성 결과.
public struct MonthlyAchievement: Sendable {

    /// 그 달의 목표. 정하지 않은 달이면 `nil`.
    public let budget: MonthlyBudget?

    /// 기록이 있는 날의 달성 결과. 기록이 없는 날은 들어 있지 않다.
    public let recordedDays: [DailyAchievement]

    /// 한 달 달성 결과를 만든다.
    public init(budget: MonthlyBudget?, recordedDays: [DailyAchievement]) {
        self.budget = budget
        self.recordedDays = recordedDays
    }
}
