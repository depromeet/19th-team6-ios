import TransactionDomain

// MARK: - PublishingTransactionRepository

/// 가져오고 저장하는 일을 `TransactionDataSource`에 맡기는 구현. 바뀐 내역을 내보내는 일이 여기에 들어온다.
public actor PublishingTransactionRepository {

    /// 내역을 가져오고 저장하는 곳. 서버일 수도, Mock일 수도 있다.
    private let dataSource: any TransactionDataSource

    /// 구현을 만든다.
    public init(dataSource: any TransactionDataSource) {
        self.dataSource = dataSource
    }
}

// MARK: - TransactionRepository

extension PublishingTransactionRepository: TransactionRepository {

    public func fetchMonthlyTransactions(year: Int, month: Int) async throws -> [Transaction] {
        try await self.dataSource.fetchMonthlyTransactions(year: year, month: month)
    }

    public func add(_ transaction: Transaction) async throws {
        try await self.dataSource.add(transaction)
    }

    public func update(_ transaction: Transaction) async throws {
        try await self.dataSource.update(transaction)
    }

    public func delete(id: Transaction.ID) async throws {
        try await self.dataSource.delete(id: id)
    }
}
