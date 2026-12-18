import Foundation

// MARK: - TransactionRepository

/// 내역을 읽고 쓰는 규약. 데이터가 어디서 오는지는 모르고, 구현은 TransactionDataProvider 모듈에 둔다.
public protocol TransactionRepository: Sendable {

    /// 기간 안에 속한 내역을 날짜 순서와 상관없이 가져온다.
    func fetchTransactions(in interval: DateInterval) async throws -> [Transaction]

    /// 내역 여러 건을 한 번에 추가한다. 하나라도 실패하면 아무것도 추가하지 않는다.
    func add(_ transactions: [Transaction]) async throws

    /// 같은 `id`의 내역을 새 값으로 바꾼다.
    func update(_ transaction: Transaction) async throws

    /// `id`에 해당하는 내역을 지운다.
    func delete(id: Transaction.ID) async throws
}
