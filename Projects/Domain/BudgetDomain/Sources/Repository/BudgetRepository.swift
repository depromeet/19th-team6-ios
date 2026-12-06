// MARK: - BudgetRepository

/// 달마다의 목표 금액을 읽고 쓰는 규약. 구현은 BudgetDataProvider 모듈에 둔다.
public protocol BudgetRepository: Sendable {

    /// 그 달의 목표를 가져온다. 아직 정하지 않은 달이면 `nil`.
    func fetchBudget(year: Int, month: Int) async throws -> MonthlyBudget?

    /// 목표를 저장한다. 같은 연월의 목표가 있으면 덮어쓴다.
    func save(_ budget: MonthlyBudget) async throws
}
