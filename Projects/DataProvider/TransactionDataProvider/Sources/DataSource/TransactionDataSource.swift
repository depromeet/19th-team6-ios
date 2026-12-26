import TransactionDomain

// MARK: - TransactionDataSource

/// 내역을 가져오고 저장하는 규약. 결과를 돌려주기만 하고, 구독한 곳에 알리는 일은 `PublishingTransactionRepository`가 맡는다.
public protocol TransactionDataSource: Sendable {

    /// `year`년 `month`월의 내역을 가져온다.
    func fetchMonthlyTransactions(year: Int, month: Int) async throws -> [Transaction]

    /// 내역 한 건을 저장한다.
    func add(_ transaction: Transaction) async throws

    /// 같은 `id`의 내역을 새 값으로 바꾼다.
    func update(_ transaction: Transaction) async throws

    /// `id`에 해당하는 내역을 지운다.
    func delete(id: Transaction.ID) async throws
}
