import Foundation

// MARK: - AddTransactionsUseCase

/// 내역 여러 건을 한 번에 추가한다.
public protocol AddTransactionsUseCase: Sendable {

    /// `transactions`를 모두 저장한다. 하나라도 실패하면 모두 저장하지 않고 에러를 던진다.
    /// 추가한 내역은 `ObserveMonthlyTransactionsUseCase`로 구독한 곳이 받는다.
    func execute(
        _ transactions: [(category: TransactionCategory, amount: Int, content: String, date: Date)]
    ) async throws
}

// MARK: - AddTransactionsUseCaseImpl

/// Repository에 내역을 추가하는 구현.
public struct AddTransactionsUseCaseImpl {

    /// 내역을 추가할 곳.
    private let transactionRepository: any TransactionRepository

    /// 구현을 만든다.
    public init(transactionRepository: any TransactionRepository) {
        self.transactionRepository = transactionRepository
    }
}

// MARK: - AddTransactionsUseCase

extension AddTransactionsUseCaseImpl: AddTransactionsUseCase {

    public func execute(
        _ transactions: [(category: TransactionCategory, amount: Int, content: String, date: Date)]
    ) async throws {
        try await self.transactionRepository.add(transactions)
    }
}
