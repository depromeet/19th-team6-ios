// MARK: - FetchMonthlyBudgetUseCase

/// 한 달의 목표를 가져온다.
public protocol FetchMonthlyBudgetUseCase: Sendable {

    /// `year`년 `month`월의 목표를 가져온다. 목표를 정하지 않은 달이면 `nil`이다.
    func execute(year: Int, month: Int) async throws -> MonthlyBudget?
}

// MARK: - FetchMonthlyBudgetUseCaseImpl

/// Repository에서 목표를 가져오는 구현.
public struct FetchMonthlyBudgetUseCaseImpl {

    /// 달마다의 목표를 읽고 쓰는 곳.
    private let budgetRepository: any BudgetRepository

    /// 구현을 만든다.
    public init(budgetRepository: any BudgetRepository) {
        self.budgetRepository = budgetRepository
    }
}

// MARK: - FetchMonthlyBudgetUseCase

extension FetchMonthlyBudgetUseCaseImpl: FetchMonthlyBudgetUseCase {

    public func execute(year: Int, month: Int) async throws -> MonthlyBudget? {
        try await self.budgetRepository.fetchMonthlyBudget(year: year, month: month)
    }
}
