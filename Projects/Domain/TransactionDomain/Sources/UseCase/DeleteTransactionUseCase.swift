// MARK: - DeleteTransactionUseCase

/// 내역을 지운다.
public protocol DeleteTransactionUseCase: Sendable {

    /// `id`의 내역을 지운다. 지운 결과는 `ObserveMonthlyTransactionsUseCase`로 구독한 곳이 받는다.
    func execute(id: Transaction.ID) async throws
}

// MARK: - DeleteTransactionUseCaseImpl

/// Repository에서 내역을 지우는 구현.
public struct DeleteTransactionUseCaseImpl {

    /// 내역을 지울 곳.
    private let transactionRepository: any TransactionRepository

    /// 구현을 만든다.
    public init(transactionRepository: any TransactionRepository) {
        self.transactionRepository = transactionRepository
    }
}

// MARK: - DeleteTransactionUseCase

extension DeleteTransactionUseCaseImpl: DeleteTransactionUseCase {

    public func execute(id: Transaction.ID) async throws {
        try await self.transactionRepository.delete(id: id)
    }
}
