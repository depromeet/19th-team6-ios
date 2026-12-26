import Combine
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

    /// 샘플 목표를 들고 시작한다.
    public init(transactionRepository: any TransactionRepository) {
        self.init(budgets: Self.sampleBudgets(), transactionRepository: transactionRepository)
    }

    /// 처음 들고 있을 목표를 받아 만든다.
    public init(budgets: [MonthlyBudget], transactionRepository: any TransactionRepository) {
        self.budgets = Dictionary(budgets.map { (Self.key(year: $0.year, month: $0.month), $0) }) { _, last in last }
        self.transactionRepository = transactionRepository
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

    /// 그 달의 지금 내역. 구독해서 처음 받은 값만 쓴다.
    private func latestTransactions(year: Int, month: Int) async throws -> [Transaction] {
        try await self.transactionRepository.loadIfNeeded(year: year, month: month)

        for await transactions in self.transactionRepository.transactionsPublisher(year: year, month: month).values {
            return transactions
        }

        return []
    }

    /// 연월을 저장소 키로 바꾼다.
    private static func key(year: Int, month: Int) -> Int {
        year * 100 + month
    }
}

// MARK: - BudgetRepository

extension MockBudgetRepository: BudgetRepository {

    public func fetchMonthlyAchievement(year: Int, month: Int) async throws -> MonthlyAchievement {
        let transactions = try await self.latestTransactions(year: year, month: month)
        let budget = self.budgets[Self.key(year: year, month: month)]
        let transactionsByDay = Dictionary(grouping: transactions) { Calendar.gregorian.startOfDay(for: $0.date) }

        // 서버처럼 기록이 있는 날만 날짜 오름차순으로 준다.
        let recordedDays = transactionsByDay.sorted { $0.key < $1.key }.map { date, transactions in
            let expense = transactions.filter { $0.category.type == .expense }.reduce(0) { $0 + $1.amount }
            let income = transactions.filter { $0.category.type == .income }.reduce(0) { $0 + $1.amount }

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
