import Foundation

import DataProviderUtils
import Network

// MARK: - BudgetAPI

/// 목표와 달성 결과를 다루는 API의 명세서 모음.
enum BudgetAPI {

    /// 한 달의 목표와 날짜별 합계, 달성 여부. 예: `GET /api/v1/ledger/monthly?yearMonth=2026-12`.
    static func fetchMonthlyLedger(year: Int, month: Int) -> Endpoint<MonthlyLedgerResponse> {
        let yearMonth = ServerDate.yearMonth(year: year, month: month)

        return Endpoint(path: "/api/v1/ledger/monthly", queryItems: [URLQueryItem(name: "yearMonth", value: yearMonth)])
    }
}
