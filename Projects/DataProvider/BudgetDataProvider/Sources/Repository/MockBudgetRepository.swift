import Foundation

import BudgetDomain
import FoundationExtension
import TransactionDomain

// MARK: - MockBudgetRepository

/// 서버 없이 메모리에 달마다의 목표를 들고 있는 구현. 저장한 목표가 앱을 끄기 전까지 유지된다.
/// 날짜별 합계와 달성 여부는 서버가 할 일을 흉내 내 내역으로 계산한다.
public actor MockBudgetRepository {

    /// 연월별 목표. 키는 `year * 100 + month`.
    private var budgets: [Int: MonthlyBudget]

    /// 합계를 낼 내역을 가져오는 곳. 앱이 다른 화면에 넣는 것과 같은 인스턴스여야 추가한 내역이 합계에 들어간다.
    private let transactionRepository: any TransactionRepository

    /// 내역이 지출인지 수입인지 가릴 카테고리를 가져오는 곳.
    private let categoryRepository: any TransactionCategoryRepository

    /// 샘플 목표를 들고 시작한다.
    public init(
        transactionRepository: any TransactionRepository,
        categoryRepository: any TransactionCategoryRepository
    ) {
        self.init(
            budgets: Self.sampleBudgets(),
            transactionRepository: transactionRepository,
            categoryRepository: categoryRepository
        )
    }

    /// 처음 들고 있을 목표를 받아 만든다.
    public init(
        budgets: [MonthlyBudget],
        transactionRepository: any TransactionRepository,
        categoryRepository: any TransactionCategoryRepository
    ) {
        self.budgets = Dictionary(budgets.map { (Self.key(year: $0.year, month: $0.month), $0) }) { _, last in last }
        self.transactionRepository = transactionRepository
        self.categoryRepository = categoryRepository
    }

    /// 지난달과 이번 달 모두 450,000원인 샘플 목표.
    private static func sampleBudgets(now: Date = Date()) -> [MonthlyBudget] {
        [-1, 0].compactMap { offset in
            guard let date = Calendar.gregorian.date(byAdding: .month, value: offset, to: now) else {
                return nil
            }

            let components = Calendar.gregorian.dateComponents([.year, .month], from: date)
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

    public func fetchMonthlyAchievement(year: Int, month: Int) async throws -> MonthlyAchievement {
        let transactions = try await self.transactionRepository.fetchMonthlyTransactions(year: year, month: month)
        let categories = try await self.categoryRepository.fetchCategories()
        let budget = self.budgets[Self.key(year: year, month: month)]
        let entriesByDay = Dictionary(
            grouping: CategorizedTransaction.make(transactions, categories: categories),
            by: { Calendar.gregorian.startOfDay(for: $0.transaction.date) }
        )

        // 서버처럼 기록이 있는 날만 날짜 오름차순으로 준다.
        let recordedDays = entriesByDay.sorted { $0.key < $1.key }.map { date, entries in
            let expense = entries.filter { $0.type == .expense }.reduce(0) { $0 + $1.transaction.amount }
            let income = entries.filter { $0.type == .income }.reduce(0) { $0 + $1.transaction.amount }

            return DailyAchievement(
                date: date,
                expense: expense,
                income: income,
                isAchieved: budget.flatMap { $0.isAchieved(dailyExpense: expense) }
            )
        }

        return MonthlyAchievement(budget: budget, recordedDays: recordedDays)
    }

    public func save(_ budget: MonthlyBudget) async throws {
        self.budgets[Self.key(year: budget.year, month: budget.month)] = budget
    }
}
