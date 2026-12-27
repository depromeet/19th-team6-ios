import Foundation

import FoundationExtension
import TransactionDomain

// MARK: - TransactionDataSource

/// 내역을 가져오고 저장하는 규약. 결과를 돌려주기만 하고, 구독한 곳에 알리는 일은 `PublishingTransactionRepository`가 맡는다.
public protocol TransactionDataSource: Sendable {

    /// `month`의 내역을 가져온다.
    func fetchMonthlyTransactions(in month: YearMonth) async throws -> [Transaction]

    /// 내역 여러 건을 한 번에 저장한다. 하나라도 실패하면 모두 저장하지 않고 에러를 던진다.
    /// - Parameter transactions: 저장하기 전의 내역. `id`는 저장할 때 붙으므로 아직 없다.
    /// - Returns: 저장된 내역. 저장하면서 붙은 `id`가 들어 있다.
    func add(
        _ transactions: [(category: TransactionCategory, amount: Int, content: String, date: Date)]
    ) async throws -> [Transaction]

    /// 같은 `id`의 내역을 새 값으로 바꾼다.
    func update(_ transaction: Transaction) async throws

    /// `id`에 해당하는 내역을 지운다.
    func delete(id: Transaction.ID) async throws
}
