import Foundation

import Network

// MARK: - TransactionAPI

/// 내역 API의 명세서 모음.
enum TransactionAPI {

    /// 한 달의 내역. 예: `GET /api/v1/transactions?year=2026&month=12`.
    static func fetchMonthlyTransactions(year: Int, month: Int) -> Endpoint<MonthlyTransactionsResponse> {
        Endpoint(
            path: "/api/v1/transactions",
            queryItems: [
                URLQueryItem(name: "year", value: String(year)),
                URLQueryItem(name: "month", value: String(month))
            ]
        )
    }
}
