// MARK: - BudgetAmountResponse

/// `GET /api/v1/ledger/budget`의 `data`. 목표 금액만 읽는다.
struct BudgetAmountResponse: Decodable, Sendable {

    /// 이달 목표 금액(원). 그 달 목표를 따로 정하지 않았으면 서버가 직전 달 목표를 이어받아 주고, 목표를 정한 적이 없으면 `nil`이다.
    let budgetAmount: Int?
}
