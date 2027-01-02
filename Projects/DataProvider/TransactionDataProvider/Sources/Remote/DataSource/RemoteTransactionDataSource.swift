import Foundation

import FoundationExtension
import Network
import TransactionDomain

// MARK: - RemoteTransactionDataSource

/// 서버 API로 내역을 가져오고 저장하는 구현.
public struct RemoteTransactionDataSource: Sendable {

    /// 서버에 요청을 보내는 통로. App이 만든 하나를 여러 구현이 같이 쓴다.
    private let client: APIClient

    /// 구현을 만든다.
    public init(client: APIClient) {
        self.client = client
    }
}

// MARK: - TransactionDataSource

extension RemoteTransactionDataSource: TransactionDataSource {

    public func fetchMonthlyTransactions(in month: YearMonth) async throws -> [Transaction] {
        let endpoint = TransactionAPI.fetchMonthlyTransactions(in: month)
        let response: MonthlyTransactionsResponse = try await self.client.send(endpoint)

        return try response.transactions.map { try $0.toDomain() }
    }

    public func fetchRecentTransactions(in category: TransactionCategory) async throws -> [Transaction] {
        let endpoint = TransactionAPI.fetchRecentTransactions(categoryID: category.id)
        let response: [RecentTransactionResponse] = try await self.client.send(endpoint)

        // TODO: 서버가 이전 내역에 `id`를 주면 그 값으로 바꾸기. 지금은 주지 않아서, 실제 내역과 겹치지 않게 음수를 넣는다.
        // 그때까지 이 `id`로 내역을 수정하거나 지우면 안 된다.
        return try response.enumerated().map { offset, transaction in
            try transaction.toDomain(id: -Int64(offset + 1), category: category)
        }
    }

    public func add(_ transactions: [TransactionSubmission]) async throws -> [Transaction] {
        let request = TransactionBulkRequest(transactions: transactions.map {
            TransactionRequest(category: $0.category, amount: $0.amount, content: $0.content, date: $0.date)
        })
        let response: [TransactionResponse] = try await self.client.send(TransactionAPI.addTransactions(request))

        return try response.map { try $0.toDomain() }
    }

    public func update(_ transaction: Transaction) async throws -> Transaction {
        let request = TransactionRequest(
            category: transaction.category,
            amount: transaction.amount,
            content: transaction.content,
            date: transaction.date
        )
        let endpoint = TransactionAPI.updateTransaction(id: transaction.id, request)
        let response: TransactionResponse = try await self.client.send(endpoint)

        return try response.toDomain()
    }

    public func delete(id: Transaction.ID) async throws {
        let _: EmptyResponse = try await self.client.send(TransactionAPI.deleteTransaction(id: id))
    }
}
