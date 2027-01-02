import Foundation

import FoundationExtension
import TransactionDomain

// MARK: - TransactionDataSource

/// 내역을 가져오고 저장하는 규약. 결과를 돌려주기만 하고, 구독한 곳에 알리는 일은 `PublishingTransactionRepository`가 맡는다.
public protocol TransactionDataSource: Sendable {

    /// `month`의 내역을 가져온다.
    func fetchMonthlyTransactions(in month: YearMonth) async throws -> [Transaction]

    /// `category`로 적은 내역 중 최근에 쓴 것부터 최대 14개를 가져온다. 내용과 금액이 같은 내역은 가장 최근 것 하나만 온다.
    func fetchRecentTransactions(in category: TransactionCategory) async throws -> [Transaction]

    /// 내역 여러 건을 한 번에 저장한다. 하나라도 실패하면 모두 저장하지 않고 에러를 던진다.
    /// - Parameter transactions: 저장할 내역.
    /// - Returns: 저장된 내역. 저장하면서 붙은 `id`가 들어 있다.
    func add(_ transactions: [TransactionSubmission]) async throws -> [Transaction]

    /// 같은 `id`의 내역을 새 값으로 바꾼다.
    /// - Returns: 저장된 내역. 카테고리 이름처럼 저장하는 쪽이 정하는 값은 넘긴 값과 다를 수 있다.
    func update(_ transaction: Transaction) async throws -> Transaction

    /// `id`에 해당하는 내역을 지운다.
    func delete(id: Transaction.ID) async throws
}
