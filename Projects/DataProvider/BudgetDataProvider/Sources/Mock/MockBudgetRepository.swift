import Foundation

import BudgetDomain
import FoundationExtension

// MARK: - MockBudgetRepository

/// 서버 없이 메모리에 달마다의 목표를 들고 있는 구현. 저장한 목표가 앱을 끄기 전까지 유지된다.
public actor MockBudgetRepository {

    /// 연월별 목표.
    private var budgets: [YearMonth: MonthlyBudget]

    /// 샘플 목표를 들고 시작한다.
    public init() {
        self.budgets = Self.sampleBudgets()
    }

    /// 지난달과 이번 달 모두 450,000원인 샘플 목표.
    private static func sampleBudgets() -> [YearMonth: MonthlyBudget] {
        let months = [-1, 0]
            .compactMap { Calendar.gregorian.date(byAdding: .month, value: $0, to: Date()) }
            .map { YearMonth(containing: $0) }

        return Dictionary(uniqueKeysWithValues: months.map {
            ($0, MonthlyBudget(year: $0.year, month: $0.month, amount: 450_000))
        })
    }
}

// MARK: - BudgetRepository

extension MockBudgetRepository: BudgetRepository {

    public func fetchMonthlyBudget(year: Int, month: Int) async throws -> MonthlyBudget? {
        self.budgets[YearMonth(year: year, month: month)]
    }

    public func save(_ budget: MonthlyBudget) async throws {
        self.budgets[YearMonth(year: budget.year, month: budget.month)] = budget
    }
}
