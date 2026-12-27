// MARK: - BudgetRepository

/// 달마다의 목표를 읽고 쓰는 규약. 구현은 BudgetDataProvider 모듈에 둔다.
public protocol BudgetRepository: Sendable {

    /// `year`년 `month`월의 목표를 가져온다. 목표를 정하지 않은 달이면 `nil`이다.
    func fetchMonthlyBudget(year: Int, month: Int) async throws -> MonthlyBudget?

    /// 목표를 저장한다. 같은 연월의 목표가 있으면 덮어쓴다.
    func save(_ budget: MonthlyBudget) async throws
}
