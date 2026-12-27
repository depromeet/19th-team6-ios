import Foundation

import DataProviderUtils
import FoundationExtension
import Network

// MARK: - BudgetAPI

/// 목표를 다루는 API의 명세서 모음.
enum BudgetAPI {

    /// 한 달의 가계부. 목표가 들어 있다. 예: `GET /api/v1/ledger/monthly?yearMonth=2026-12`.
    static func fetchMonthlyLedger(in month: YearMonth) -> Endpoint<MonthlyLedgerResponse> {
        let yearMonth = ServerDate.string(from: month)

        return Endpoint(path: "/api/v1/ledger/monthly", queryItems: [URLQueryItem(name: "yearMonth", value: yearMonth)])
    }

    /// 한 달의 목표 저장. `PUT /api/v1/ledger/budget`.
    static func updateBudget(_ request: BudgetUpdateRequest) -> Endpoint<EmptyResponse> {
        Endpoint(path: "/api/v1/ledger/budget", method: .put, body: request)
    }
}
