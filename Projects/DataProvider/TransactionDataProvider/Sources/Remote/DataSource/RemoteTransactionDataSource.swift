import Foundation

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

    public func fetchMonthlyTransactions(year: Int, month: Int) async throws -> [Transaction] {
        let endpoint = TransactionAPI.fetchMonthlyTransactions(year: year, month: month)
        let response: MonthlyTransactionsResponse = try await self.client.send(endpoint)

        return try response.transactions.map { try $0.toDomain() }
    }

    public func add(
        _: [(category: TransactionCategory, amount: Int, content: String, date: Date)]
    ) async throws -> [Transaction] {
        // TODO: 내역 추가 화면을 서버에 연결할 때 `POST /api/v1/transactions/bulk`로 구현한다.
        throw TransactionRemoteError.notImplemented
    }

    public func update(_: Transaction) async throws {
        // TODO: 내역 수정 화면을 서버에 연결할 때 `PATCH /api/v1/transactions/{id}`로 구현한다.
        throw TransactionRemoteError.notImplemented
    }

    public func delete(id _: Transaction.ID) async throws {
        // TODO: 내역 삭제를 서버에 연결할 때 `DELETE /api/v1/transactions/{id}`로 구현한다.
        throw TransactionRemoteError.notImplemented
    }
}
