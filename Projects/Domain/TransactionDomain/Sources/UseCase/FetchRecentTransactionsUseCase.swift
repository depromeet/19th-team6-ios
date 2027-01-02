// MARK: - FetchRecentTransactionsUseCase

/// 다시 적기 쉽도록 전에 쓴 내역을 가져온다.
public protocol FetchRecentTransactionsUseCase: Sendable {

    /// `category`로 적은 내역 중 최근에 쓴 것부터 가져온다. 내용과 금액이 같은 내역은 하나만 온다. 없으면 빈 배열이다.
    func execute(in category: TransactionCategory) async throws -> [Transaction]
}

// MARK: - FetchRecentTransactionsUseCaseImpl

/// Repository에서 전에 쓴 내역을 가져오는 구현.
public struct FetchRecentTransactionsUseCaseImpl {

    /// 전에 쓴 내역을 가져올 곳.
    private let transactionRepository: any TransactionRepository

    /// 구현을 만든다.
    public init(transactionRepository: any TransactionRepository) {
        self.transactionRepository = transactionRepository
    }
}

// MARK: - FetchRecentTransactionsUseCase

extension FetchRecentTransactionsUseCaseImpl: FetchRecentTransactionsUseCase {

    public func execute(in category: TransactionCategory) async throws -> [Transaction] {
        try await self.transactionRepository.fetchRecentTransactions(in: category)
    }
}
