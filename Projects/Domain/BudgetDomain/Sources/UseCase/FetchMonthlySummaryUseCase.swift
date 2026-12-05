import Foundation

import FoundationExtension
import TransactionDomain

// MARK: - FetchMonthlySummaryUseCase

/// 한 달의 날짜별 합계와 목표 달성 여부를 만든다.
public protocol FetchMonthlySummaryUseCase: Sendable {

    /// `year`년 `month`월의 요약을 가져온다.
    func execute(year: Int, month: Int) async throws -> MonthlySummary
}

// MARK: - FetchMonthlySummaryUseCaseImpl

/// 내역·카테고리·목표를 각 Repository에서 받아 날짜별로 합치는 구현.
public struct FetchMonthlySummaryUseCaseImpl {

    /// 그 달의 내역을 가져오는 곳.
    private let transactionRepository: any TransactionRepository

    /// 내역이 지출인지 수입인지 가리기 위한 카테고리 목록을 가져오는 곳.
    private let categoryRepository: any TransactionCategoryRepository

    /// 그 달의 목표를 가져오는 곳.
    private let budgetRepository: any BudgetRepository

    /// 날짜를 하루 단위로 나누는 기준.
    private let calendar: Calendar

    /// 구현을 만든다.
    public init(
        transactionRepository: any TransactionRepository,
        categoryRepository: any TransactionCategoryRepository,
        budgetRepository: any BudgetRepository,
        calendar: Calendar = .current
    ) {
        self.transactionRepository = transactionRepository
        self.categoryRepository = categoryRepository
        self.budgetRepository = budgetRepository
        self.calendar = calendar
    }
}

// MARK: - FetchMonthlySummaryUseCase

extension FetchMonthlySummaryUseCaseImpl: FetchMonthlySummaryUseCase {

    public func execute(year: Int, month: Int) async throws -> MonthlySummary {
        guard let interval = self.calendar.dateInterval(year: year, month: month),
              let numberOfDays = self.calendar.numberOfDays(year: year, month: month)
        else {
            return MonthlySummary(budget: nil, days: [])
        }

        // 세 Repository에 동시에 요청하고, 모두 올 때까지 기다린다.
        async let transactions = self.transactionRepository.fetchTransactions(in: interval)
        async let categories = self.categoryRepository.fetchCategories()
        async let budget = self.budgetRepository.fetchBudget(year: year, month: month)

        let (fetchedTransactions, fetchedCategories, fetchedBudget) = try await (transactions, categories, budget)

        // 카테고리를 찾을 수 없는 내역은 목표 판정에서 빠지지 않도록 지출로 본다.
        let kindByCategoryID = Dictionary(fetchedCategories.map { ($0.id, $0.kind) }) { first, _ in first }

        let isIncome: (Transaction) -> Bool = { kindByCategoryID[$0.categoryID] == .income }

        // 날짜(0시)별로 묶는다.
        let transactionsByDay = Dictionary(grouping: fetchedTransactions) { self.calendar.startOfDay(for: $0.date) }

        // 내역이 없는 날도 빠지지 않게 1일부터 말일까지 하루씩 요약을 만든다.
        let days = (0 ..< numberOfDays).compactMap { offset -> DailySummary? in
            guard let date = self.calendar.date(byAdding: .day, value: offset, to: interval.start) else {
                return nil
            }

            let dayTransactions = transactionsByDay[date] ?? []
            let expense = dayTransactions.filter { !isIncome($0) }.reduce(0) { $0 + $1.amount }
            let income = dayTransactions.filter(isIncome).reduce(0) { $0 + $1.amount }

            return DailySummary(
                date: date,
                expense: expense,
                income: income,
                isAchieved: fetchedBudget.flatMap { $0.isAchieved(dailyExpense: expense, calendar: self.calendar) }
            )
        }

        return MonthlySummary(budget: fetchedBudget, days: days)
    }
}
