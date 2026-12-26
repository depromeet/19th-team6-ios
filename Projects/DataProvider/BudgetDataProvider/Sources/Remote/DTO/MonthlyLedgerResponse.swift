import Foundation

import BudgetDomain
import DataProviderUtils

// MARK: - MonthlyLedgerResponse

/// `GET /api/v1/ledger/monthly`의 `data`. 쓰는 필드만 읽는다.
struct MonthlyLedgerResponse: Decodable, Sendable {

    /// 이달 목표 금액(원). 목표를 정하지 않은 달이면 `nil`이다. 아직 기록이 없는 달은 서버가 직전 달 목표를 이어받아 준다.
    let budgetAmount: Int?

    /// 기록이 있는 날의 합계와 달성 여부. 날짜 오름차순이다.
    let days: [DailyLedgerResponse]
}

// MARK: - DailyLedgerResponse

/// 서버가 계산한 하루 합계와 목표 달성 여부.
struct DailyLedgerResponse: Decodable, Sendable {

    /// 날짜. 예: `"2026-12-18"`.
    let date: String

    /// 그날 지출 합계(원).
    let expense: Int

    /// 그날 수입 합계(원).
    let income: Int

    /// 그날 지출이 하루 목표 이하인지. 목표를 정하지 않은 달이면 `nil`이다.
    let goalAchieved: Bool?
}

// MARK: - 도메인 변환

extension MonthlyLedgerResponse {

    /// `year`년 `month`월의 달성 결과로 바꾼다. 응답에는 연월이 문자열로만 있어, 요청한 연월을 받아 쓴다.
    func toDomain(year: Int, month: Int) throws -> MonthlyAchievement {
        try MonthlyAchievement(
            budget: self.budgetAmount.map { MonthlyBudget(year: year, month: month, amount: $0) },
            recordedDays: self.days.map { try $0.toDomain() }
        )
    }
}

extension DailyLedgerResponse {

    /// 하루 달성 결과로 바꾼다. 날짜는 기기 시간대의 그날 0시가 된다. 날짜 형식이 다르면 에러를 던진다.
    func toDomain() throws -> DailyAchievement {
        try DailyAchievement(
            date: ServerDate.date(from: self.date),
            expense: self.expense,
            income: self.income,
            isAchieved: self.goalAchieved
        )
    }
}
