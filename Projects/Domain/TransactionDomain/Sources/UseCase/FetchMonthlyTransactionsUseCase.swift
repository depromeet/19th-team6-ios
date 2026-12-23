// MARK: - FetchMonthlyTransactionsUseCase

/// 한 달의 내역을 카테고리와 함께 가져온다.
public protocol FetchMonthlyTransactionsUseCase: Sendable {

    /// `year`년 `month`월의 내역을 가져온다.
    func execute(year: Int, month: Int) async throws -> [CategorizedTransaction]
}

// MARK: - FetchMonthlyTransactionsUseCaseImpl

/// 그 달의 내역과 카테고리를 각 Repository에서 동시에 받아 묶는 구현.
public struct FetchMonthlyTransactionsUseCaseImpl {

    /// 그 달의 내역을 가져오는 곳.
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

// MARK: - FetchMonthlyTransactionsUseCase

extension FetchMonthlyTransactionsUseCaseImpl: FetchMonthlyTransactionsUseCase {

    public func execute(year: Int, month: Int) async throws -> [CategorizedTransaction] {
        async let transactions = self.transactionRepository.fetchMonthlyTransactions(year: year, month: month)
        async let categories = self.categoryRepository.fetchCategories()

        let (fetchedTransactions, fetchedCategories) = try await (transactions, categories)

        return CategorizedTransaction.make(fetchedTransactions, categories: fetchedCategories)
    }
}
