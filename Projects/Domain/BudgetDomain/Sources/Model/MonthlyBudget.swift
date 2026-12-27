import FoundationExtension

// MARK: - MonthlyBudget

/// 한 달의 목표 금액. 사용자는 이달 목표만 정하고, 하루 목표는 그 달 일수로 나눠 정한다.
public struct MonthlyBudget: Sendable {

    /// 목표가 적용되는 달.
    public let month: YearMonth

    /// 이달 목표 금액(원).
    public let amount: Int

    /// 한 달의 목표를 만든다.
    public init(month: YearMonth, amount: Int) {
        self.month = month
        self.amount = amount
    }

    /// 하루 목표 금액. 이달 목표를 그 달 일수로 나누고 원 단위 아래는 버린다.
    public var dailyGoal: Int {
        self.amount / self.month.numberOfDays
    }

    /// 하루 지출 합계로 그날 목표를 지켰는지 판정한다. 하루 목표와 같게 쓴 날도 지킨 것으로 본다.
    public func isAchieved(dailyExpense: Int) -> Bool {
        dailyExpense <= self.dailyGoal
    }
}
