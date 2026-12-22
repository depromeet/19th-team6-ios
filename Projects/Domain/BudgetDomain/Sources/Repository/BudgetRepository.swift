// MARK: - BudgetRepository

/// 달마다의 목표와 그 달성 결과를 읽고, 목표를 쓰는 규약. 구현은 BudgetDataProvider 모듈에 둔다.
public protocol BudgetRepository: Sendable {

    /// 그 달의 목표와 날짜별 달성 결과를 가져온다. 날짜별 결과에는 기록이 있는 날만 들어 있다.
    func fetchMonthlyAchievement(year: Int, month: Int) async throws -> MonthlyAchievement

    /// 목표를 저장한다. 같은 연월의 목표가 있으면 덮어쓴다.
    func save(_ budget: MonthlyBudget) async throws
}
