import Foundation

// MARK: - DailyAchievement

/// 하루 동안 쓴 돈과 번 돈의 합계, 그리고 그날 목표를 지켰는지.
public struct DailyAchievement: Sendable {

    /// 그날의 시작 시각(기기 시간대 기준 0시). 시각은 의미가 없고 날짜만 쓴다.
    public let date: Date

    /// 그날 지출 합계(원).
    public let expense: Int

    /// 그날 수입 합계(원).
    public let income: Int

    /// 하루 목표를 지켰는지. 그 달 목표가 없으면 `nil`.
    /// 기록이 없는 날은 지출 0원으로 판정해서 미래 날짜도 `true`일 수 있다. 오늘과 미래 날짜를 어떻게 보여 줄지는 화면이 정한다.
    public let isAchieved: Bool?

    /// 하루 달성 결과를 만든다.
    public init(date: Date, expense: Int, income: Int, isAchieved: Bool?) {
        self.date = date
        self.expense = expense
        self.income = income
        self.isAchieved = isAchieved
    }
}
