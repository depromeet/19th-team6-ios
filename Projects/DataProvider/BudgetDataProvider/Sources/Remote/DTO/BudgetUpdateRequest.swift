// MARK: - BudgetUpdateRequest

/// `PUT /api/v1/ledger/budget`의 바디. 서버는 이번 달과 미래 달만 받는다.
struct BudgetUpdateRequest: Encodable, Sendable {

    /// 목표를 저장할 달. 예: `"2026-12"`.
    let yearMonth: String

    /// 이달 목표 금액(원). 서버는 0부터 99,999,999까지 받는다.
    let budgetAmount: Int
}
