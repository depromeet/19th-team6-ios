import Foundation

import BudgetDomain
import Network

// MARK: - RemoteBudgetRepository

/// 서버 API로 달마다의 목표를 가져오는 구현.
public struct RemoteBudgetRepository: Sendable {

    /// 서버에 요청을 보내는 통로. App이 만든 하나를 여러 Repository가 같이 쓴다.
    private let client: APIClient

    /// 구현을 만든다.
    public init(client: APIClient) {
        self.client = client
    }
}

// MARK: - BudgetRepository

extension RemoteBudgetRepository: BudgetRepository {

    // TODO: 서버에 `GET /api/v1/ledger/budget`이 구현되면 월별 가계부 대신 그걸로 교체한다.
    public func fetchMonthlyBudget(year: Int, month: Int) async throws -> MonthlyBudget? {
        let endpoint = BudgetAPI.fetchMonthlyLedger(year: year, month: month)
        let response: MonthlyLedgerResponse = try await self.client.send(endpoint)

        return response.budgetAmount.map { MonthlyBudget(year: year, month: month, amount: $0) }
    }

    public func save(_: MonthlyBudget) async throws {
        // TODO: 목표 설정 화면을 서버에 연결할 때 `PUT /api/v1/ledger/budget`으로 구현한다.
        throw BudgetRemoteError.notImplemented
    }
}
