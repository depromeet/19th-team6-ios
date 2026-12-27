// MARK: - SaveMonthlyBudgetUseCase

/// 한 달의 목표를 저장한다.
public protocol SaveMonthlyBudgetUseCase: Sendable {

    /// `budget`을 저장한다. 같은 연월의 목표가 있으면 덮어쓴다. 저장하지 못하면 에러를 던진다.
    func execute(_ budget: MonthlyBudget) async throws
}

// MARK: - SaveMonthlyBudgetUseCaseImpl

/// Repository에 목표를 저장하는 구현.
public struct SaveMonthlyBudgetUseCaseImpl {

    /// 달마다의 목표를 읽고 쓰는 곳.
    private let budgetRepository: any BudgetRepository

    /// 구현을 만든다.
    public init(budgetRepository: any BudgetRepository) {
        self.budgetRepository = budgetRepository
    }
}

// MARK: - SaveMonthlyBudgetUseCase

extension SaveMonthlyBudgetUseCaseImpl: SaveMonthlyBudgetUseCase {

    public func execute(_ budget: MonthlyBudget) async throws {
        try await self.budgetRepository.save(budget)
    }
}
