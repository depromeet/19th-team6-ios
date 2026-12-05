import Foundation

import FoundationExtension

// MARK: - FetchDailySummariesUseCase

/// 한 달의 날짜별 지출·수입 합계를 만든다.
public protocol FetchDailySummariesUseCase: Sendable {

    /// `year`년 `month`월의 1일부터 말일까지 하루씩 합계를 가져온다. 내역이 없는 날도 합계 0으로 들어 있다.
    func execute(year: Int, month: Int) async throws -> [DailySummary]
}

// MARK: - FetchDailySummariesUseCaseImpl

/// 내역과 카테고리를 각 Repository에서 받아 날짜별로 더하는 구현.
public struct FetchDailySummariesUseCaseImpl {

    /// 그 달의 내역을 가져오는 곳.
    private let transactionRepository: any TransactionRepository

    /// 내역이 지출인지 수입인지 가리기 위한 카테고리 목록을 가져오는 곳.
    private let categoryRepository: any TransactionCategoryRepository

    /// 날짜를 하루 단위로 나누는 기준.
    private let calendar: Calendar

    /// 구현을 만든다.
    public init(
        transactionRepository: any TransactionRepository,
        categoryRepository: any TransactionCategoryRepository,
        calendar: Calendar = .current
    ) {
        self.transactionRepository = transactionRepository
        self.categoryRepository = categoryRepository
        self.calendar = calendar
    }
}

// MARK: - FetchDailySummariesUseCase

extension FetchDailySummariesUseCaseImpl: FetchDailySummariesUseCase {

    public func execute(year: Int, month: Int) async throws -> [DailySummary] {
        guard let interval = self.calendar.dateInterval(year: year, month: month),
              let numberOfDays = self.calendar.numberOfDays(year: year, month: month)
        else {
            return []
        }

        // 두 Repository에 동시에 요청하고, 모두 올 때까지 기다린다.
        async let transactions = self.transactionRepository.fetchTransactions(in: interval)
        async let categories = self.categoryRepository.fetchCategories()

        let (fetchedTransactions, fetchedCategories) = try await (transactions, categories)

        // 카테고리를 찾을 수 없는 내역은 나간 돈이 합계에서 빠지지 않도록 지출로 본다. 카테고리를 지우면 서버가 내역을 기타로 옮기므로 보통은 생기지 않는다.
        let kindByCategoryID = Dictionary(fetchedCategories.map { ($0.id, $0.kind) }) { first, _ in first }

        let isIncome: (Transaction) -> Bool = { kindByCategoryID[$0.categoryID] == .income }

        // 날짜(0시)별로 묶는다.
        let transactionsByDay = Dictionary(grouping: fetchedTransactions) { self.calendar.startOfDay(for: $0.date) }

        // 내역이 없는 날도 빠지지 않게 1일부터 말일까지 하루씩 합계를 만든다.
        return (0 ..< numberOfDays).compactMap { offset -> DailySummary? in
            guard let date = self.calendar.date(byAdding: .day, value: offset, to: interval.start) else {
                return nil
            }

            let dayTransactions = transactionsByDay[date] ?? []
            let expense = dayTransactions.filter { !isIncome($0) }.reduce(0) { $0 + $1.amount }
            let income = dayTransactions.filter(isIncome).reduce(0) { $0 + $1.amount }

            return DailySummary(date: date, expense: expense, income: income)
        }
    }
}
