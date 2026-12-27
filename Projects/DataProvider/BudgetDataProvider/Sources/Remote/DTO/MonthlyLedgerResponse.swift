// MARK: - MonthlyLedgerResponse

/// `GET /api/v1/ledger/monthly`의 `data`. 목표만 읽는다.
struct MonthlyLedgerResponse: Decodable, Sendable {

    /// 이달 목표 금액(원). 목표를 정하지 않은 달이면 `nil`이다. 아직 기록이 없는 달은 서버가 직전 달 목표를 이어받아 준다.
    let budgetAmount: Int?
}
