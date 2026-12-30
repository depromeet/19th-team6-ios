import Combine

import FoundationExtension

// MARK: - ObserveMonthlyTransactionsUseCase

/// 한 달의 내역을 구독한다.
public protocol ObserveMonthlyTransactionsUseCase: Sendable {

    /// `month`의 내역을 구독한다. 그 달을 받아 왔을 때와, 그 달 내역이 바뀔 때마다 받는다.
    func execute(in month: YearMonth) -> AnyPublisher<[Transaction], Never>
}

// MARK: - ObserveMonthlyTransactionsUseCaseImpl

/// Repository의 그 달 내역을 그대로 구독하게 하는 구현.
public struct ObserveMonthlyTransactionsUseCaseImpl {

    /// 그 달의 내역을 구독할 곳.
    private let transactionRepository: any TransactionRepository

    /// 구현을 만든다.
    public init(transactionRepository: any TransactionRepository) {
        self.transactionRepository = transactionRepository
    }
}

// MARK: - ObserveMonthlyTransactionsUseCase

extension ObserveMonthlyTransactionsUseCaseImpl: ObserveMonthlyTransactionsUseCase {

    public func execute(in month: YearMonth) -> AnyPublisher<[Transaction], Never> {
        self.transactionRepository.transactionsPublisher(in: month)
    }
}
