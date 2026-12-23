import Foundation

import FoundationExtension

// MARK: - FetchDailyTransactionsUseCase

/// 하루의 내역을 카테고리와 함께 가져온다.
public protocol FetchDailyTransactionsUseCase: Sendable {

    /// `date`가 속한 날의 내역을 가져온다.
    func execute(date: Date) async throws -> [CategorizedTransaction]
}

// MARK: - FetchDailyTransactionsUseCaseImpl

/// 내역과 카테고리를 각 Repository에서 받아 묶는 구현.
public struct FetchDailyTransactionsUseCaseImpl {

    /// 그날의 내역을 가져오는 곳.
    private let transactionRepository: any TransactionRepository

    /// 내역에 붙일 카테고리 목록을 가져오는 곳.
    private let categoryRepository: any TransactionCategoryRepository

    /// 구현을 만든다.
    public init(
        transactionRepository: any TransactionRepository,
        categoryRepository: any TransactionCategoryRepository
    ) {
        self.transactionRepository = transactionRepository
        self.categoryRepository = categoryRepository
    }
}

// MARK: - FetchDailyTransactionsUseCase

extension FetchDailyTransactionsUseCaseImpl: FetchDailyTransactionsUseCase {

    public func execute(date: Date) async throws -> [CategorizedTransaction] {
        guard let interval = Calendar.gregorian.dateInterval(of: .day, for: date) else {
            return []
        }

        async let transactions = self.transactionRepository.fetchTransactions(in: interval)
        async let categories = self.categoryRepository.fetchCategories()

        let (fetchedTransactions, fetchedCategories) = try await (transactions, categories)

        return CategorizedTransaction.make(fetchedTransactions, categories: fetchedCategories)
    }
}
