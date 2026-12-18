// MARK: - AddTransactionsUseCase

/// 내역 여러 건을 한 번에 기록한다.
public protocol AddTransactionsUseCase: Sendable {

    /// `transactions`를 모두 기록한다. 하나라도 실패하면 아무것도 기록하지 않는다.
    func execute(_ transactions: [Transaction]) async throws
}

// MARK: - AddTransactionsUseCaseImpl

/// 내역을 Repository에 그대로 넘기는 구현.
public struct AddTransactionsUseCaseImpl {

    /// 내역을 저장하는 곳.
    private let repository: any TransactionRepository

    /// 구현을 만든다.
    public init(repository: any TransactionRepository) {
        self.repository = repository
    }
}

// MARK: - AddTransactionsUseCase

extension AddTransactionsUseCaseImpl: AddTransactionsUseCase {

    public func execute(_ transactions: [Transaction]) async throws {
        try await self.repository.add(transactions)
    }
}
