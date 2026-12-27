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

    public func add(
        _ transactions: [(category: TransactionCategory, amount: Int, content: String, date: Date)]
    ) async throws -> [Transaction] {
        let request = TransactionBulkRequest(transactions: transactions.map {
            TransactionRequest(category: $0.category, amount: $0.amount, content: $0.content, date: $0.date)
        })
        let response: [TransactionResponse] = try await self.client.send(TransactionAPI.addTransactions(request))

        return try response.map { try $0.toDomain() }
    }

    public func update(_ transaction: Transaction) async throws {
        let request = TransactionRequest(
            category: transaction.category,
            amount: transaction.amount,
            content: transaction.content,
            date: transaction.date
        )
        let endpoint = TransactionAPI.updateTransaction(id: transaction.id, request)
        let _: TransactionResponse = try await self.client.send(endpoint)
    }

    public func delete(id: Transaction.ID) async throws {
        let _: EmptyResponse = try await self.client.send(TransactionAPI.deleteTransaction(id: id))
    }
}
