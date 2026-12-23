// MARK: - TransactionRepository

/// 내역을 읽고 쓰는 규약. 데이터가 어디서 오는지는 모르고, 구현은 TransactionDataProvider 모듈에 둔다.
public protocol TransactionRepository: Sendable {

    /// `year`년 `month`월의 내역을 날짜 순서와 상관없이 가져온다.
    func fetchMonthlyTransactions(year: Int, month: Int) async throws -> [Transaction]

    /// 내역 한 건을 추가한다.
    func add(_ transaction: Transaction) async throws

    /// 같은 `id`의 내역을 새 값으로 바꾼다.
    func update(_ transaction: Transaction) async throws

    /// `id`에 해당하는 내역을 지운다.
    func delete(id: Transaction.ID) async throws
}
