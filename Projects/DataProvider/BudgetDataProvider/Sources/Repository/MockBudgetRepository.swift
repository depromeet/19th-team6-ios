import Foundation

import BudgetDomain
import FoundationExtension

// MARK: - MockBudgetRepository

/// 서버 없이 메모리에 달마다의 목표를 들고 있는 구현. 저장한 목표가 앱을 끄기 전까지 유지된다.
public actor MockBudgetRepository {

    /// 연월별 목표. 키는 `year * 100 + month`.
    private var budgets: [Int: MonthlyBudget]

    /// 샘플 목표를 들고 시작한다.
    public init() {
        self.init(budgets: Self.sampleBudgets())
    }

    /// 처음 들고 있을 목표를 받아 만든다.
    public init(budgets: [MonthlyBudget]) {
        self.budgets = Dictionary(budgets.map { (Self.key(year: $0.year, month: $0.month), $0) }) { _, last in last }
    }

    /// 지난달과 이번 달 모두 450,000원인 샘플 목표.
    private static func sampleBudgets(now: Date = Date(), calendar: Calendar = .gregorian) -> [MonthlyBudget] {
        [-1, 0].compactMap { offset in
            guard let date = calendar.date(byAdding: .month, value: offset, to: now) else {
                return nil
            }

            let components = calendar.dateComponents([.year, .month], from: date)
            guard let year = components.year, let month = components.month else {
                return nil
            }

            return MonthlyBudget(year: year, month: month, amount: 450_000)
        }
    }

    /// 연월을 저장소 키로 바꾼다.
    private static func key(year: Int, month: Int) -> Int {
        year * 100 + month
    }
}

// MARK: - BudgetRepository

extension MockBudgetRepository: BudgetRepository {

    public func fetchBudget(year: Int, month: Int) async throws -> MonthlyBudget? {
        self.budgets[Self.key(year: year, month: month)]
    }

    public func save(_ budget: MonthlyBudget) async throws {
        self.budgets[Self.key(year: budget.year, month: budget.month)] = budget
    }
}
