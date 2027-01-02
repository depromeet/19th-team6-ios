import Foundation

import FoundationExtension
import Network

// MARK: - TransactionAPI

/// 내역 API의 명세서 모음.
enum TransactionAPI {

    /// 한 달의 내역. 예: `GET /api/v1/transactions?year=2026&month=12`.
    static func fetchMonthlyTransactions(in month: YearMonth) -> Endpoint<MonthlyTransactionsResponse> {
        Endpoint(
            path: "/api/v1/transactions",
            queryItems: [
                URLQueryItem(name: "year", value: String(month.year)),
                URLQueryItem(name: "month", value: String(month.month))
            ]
        )
    }

    /// 한 카테고리의 이전 내역. 최대 14개가 온다. 예: `GET /api/v1/transactions/recent?categoryId=1`.
    static func fetchRecentTransactions(categoryID: Int64) -> Endpoint<[RecentTransactionResponse]> {
        Endpoint(
            path: "/api/v1/transactions/recent",
            queryItems: [URLQueryItem(name: "categoryId", value: String(categoryID))]
        )
    }

    /// 내역 여러 건 저장. 응답은 요청한 순서대로 온다. `POST /api/v1/transactions/bulk`.
    static func addTransactions(_ request: TransactionBulkRequest) -> Endpoint<[TransactionResponse]> {
        Endpoint(path: "/api/v1/transactions/bulk", method: .post, body: request)
    }

    // TODO: 내역 수정 시트를 만들 때 공유할 그룹(`groupIds`)도 보내기. 지금은 보내지 않는다
    /// 내역 한 건의 모든 값을 바꾸기. 예: `PATCH /api/v1/transactions/100`.
    static func updateTransaction(id: Int64, _ request: TransactionRequest) -> Endpoint<TransactionResponse> {
        Endpoint(path: "/api/v1/transactions/\(id)", method: .patch, body: request)
    }

    /// 내역 한 건 지우기. 예: `DELETE /api/v1/transactions/100`.
    static func deleteTransaction(id: Int64) -> Endpoint<EmptyResponse> {
        Endpoint(path: "/api/v1/transactions/\(id)", method: .delete)
    }
}
