import FoundationExtension

// MARK: - LoadMonthlyTransactionsUseCase

/// 한 달의 내역을 받아 오게 한다.
public protocol LoadMonthlyTransactionsUseCase: Sendable {

    /// `month`를 아직 안 받았으면 받아 온다. 결과는 `ObserveMonthlyTransactionsUseCase`로 구독해 받는다.
    func execute(in month: YearMonth) async throws
}

// MARK: - LoadMonthlyTransactionsUseCaseImpl

/// Repository에 그 달의 내역을 받아 오게 하는 구현.
public struct LoadMonthlyTransactionsUseCaseImpl {

    /// 그 달의 내역을 받아 올 곳.
    private let transactionRepository: any TransactionRepository

    /// 구현을 만든다.
    public init(transactionRepository: any TransactionRepository) {
        self.transactionRepository = transactionRepository
    }
}

// MARK: - LoadMonthlyTransactionsUseCase

extension LoadMonthlyTransactionsUseCaseImpl: LoadMonthlyTransactionsUseCase {

    public func execute(in month: YearMonth) async throws {
        try await self.transactionRepository.loadIfNeeded(in: month)
    }
}
