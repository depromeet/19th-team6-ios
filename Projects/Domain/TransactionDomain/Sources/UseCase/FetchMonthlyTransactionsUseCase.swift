// MARK: - FetchMonthlyTransactionsUseCase

/// 한 달의 내역을 가져온다.
public protocol FetchMonthlyTransactionsUseCase: Sendable {

    /// `year`년 `month`월의 내역을 가져온다.
    func execute(year: Int, month: Int) async throws -> [Transaction]
}

// MARK: - FetchMonthlyTransactionsUseCaseImpl

/// 그 달의 내역을 Repository에서 받아 그대로 돌려주는 구현.
public struct FetchMonthlyTransactionsUseCaseImpl {

    /// 그 달의 내역을 가져오는 곳.
    private let transactionRepository: any TransactionRepository

    /// 구현을 만든다.
    public init(transactionRepository: any TransactionRepository) {
        self.transactionRepository = transactionRepository
    }
}

// MARK: - FetchMonthlyTransactionsUseCase

extension FetchMonthlyTransactionsUseCaseImpl: FetchMonthlyTransactionsUseCase {

    public func execute(year: Int, month: Int) async throws -> [Transaction] {
        try await self.transactionRepository.fetchMonthlyTransactions(year: year, month: month)
    }
}
