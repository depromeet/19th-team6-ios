// MARK: - UpdateTransactionUseCase

/// 내역의 카테고리, 내용, 금액, 날짜를 고친다.
public protocol UpdateTransactionUseCase: Sendable {

    /// 같은 `id`의 내역을 `transaction`으로 바꾼다. 바뀐 내역은 `ObserveMonthlyTransactionsUseCase`로 구독한 곳이 받는다.
    func execute(_ transaction: Transaction) async throws
}

// MARK: - UpdateTransactionUseCaseImpl

/// Repository의 내역을 고치는 구현.
public struct UpdateTransactionUseCaseImpl {

    /// 내역을 고칠 곳.
    private let transactionRepository: any TransactionRepository

    /// 구현을 만든다.
    public init(transactionRepository: any TransactionRepository) {
        self.transactionRepository = transactionRepository
    }
}

// MARK: - UpdateTransactionUseCase

extension UpdateTransactionUseCaseImpl: UpdateTransactionUseCase {

    public func execute(_ transaction: Transaction) async throws {
        try await self.transactionRepository.update(transaction)
    }
}
