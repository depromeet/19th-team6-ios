import Foundation

import Network
import TransactionDomain

// MARK: - RemoteTransactionRepository

/// 서버 API로 내역을 가져오는 구현.
public struct RemoteTransactionRepository: Sendable {

    /// 서버에 요청을 보내는 통로. App이 만든 하나를 여러 Repository가 같이 쓴다.
    private let client: APIClient

    /// 구현을 만든다.
    public init(client: APIClient) {
        self.client = client
    }
}

// MARK: - TransactionRepository

extension RemoteTransactionRepository: TransactionRepository {

    public func fetchMonthlyTransactions(year: Int, month: Int) async throws -> [Transaction] {
        // TODO: 지금은 받은 달을 홈 ViewModel이 들고 있어서, 다른 화면에서 내역을 바꿔도 홈이 모른다.
        // 가계부를 Combine 구독으로 바꿀 때 받은 달을 Repository가 들고 있게 한다. 내역을 바꾸면 BudgetRepository의 합계도 같이 갱신해야 한다.
        let endpoint = TransactionAPI.fetchMonthlyTransactions(year: year, month: month)
        let response: MonthlyTransactionsResponse = try await self.client.send(endpoint)

        return try response.transactions.map { try $0.toDomain() }
    }

    public func add(_: Transaction) async throws {
        // TODO: 내역 추가 화면을 서버에 연결할 때 `POST /api/v1/transactions`로 구현한다.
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
