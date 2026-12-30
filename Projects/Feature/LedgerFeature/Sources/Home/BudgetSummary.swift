// MARK: - BudgetSummary

/// 요약 카드에 보일 값. 오늘이나 이번 달의 목표 대비 지출이다.
struct BudgetSummary: Equatable {

    /// 무엇을 기준으로 볼지.
    enum Period: CaseIterable {

        /// 오늘 지출과 하루 목표.
        case today

        /// 이번 달 지출과 이달 목표.
        case month
    }

    /// 목표가 얼마나 남았는지에 따른 단계. 게이지 색이 이 값을 따른다.
    enum Level {

        /// 여유 있게 남았다.
        case comfortable

        /// 얼마 남지 않았다.
        case warning

        /// 거의 다 썼거나 목표를 넘었다.
        case danger

        /// 목표를 정하지 않아 알 수 없다.
        case noGoal
    }

    /// 오늘 기준인지 이번 달 기준인지.
    let period: Period

    /// 쓴 금액(원).
    let spent: Int

    /// 목표 금액(원). 오늘 기준이면 하루 목표다. 목표를 정하지 않았으면 `nil`이다.
    let goal: Int?

    /// 목표를 넘게 썼는지. 목표와 같게 쓴 건 넘은 게 아니고, 목표를 정하지 않았으면 `false`다.
    var isOver: Bool {
        self.goal.map { self.spent > $0 } ?? false
    }

    /// 남은 금액(원). 목표를 넘었으면 넘은 금액이다. 항상 0 이상이고, 목표를 정하지 않았으면 0이다.
    var difference: Int {
        self.goal.map { abs($0 - self.spent) } ?? 0
    }

    /// 목표에서 남은 금액이 차지하는 비율. 목표를 넘었으면 넘은 금액의 비율이라 1보다 클 수 있다.
    /// 예: 목표 10,000원에 4,000원 지출 → 0.6 / 12,000원 지출 → 0.2. 목표가 0원이거나 정하지 않았으면 1이다.
    var ratio: Double {
        guard let goal = self.goal, goal > 0 else {
            return 1
        }

        return Double(self.difference) / Double(goal)
    }

    /// 지금 단계.
    var level: Level {
        guard self.goal != nil else {
            return .noGoal
        }

        if self.isOver || self.ratio < LedgerPolicy.warningRemainingRatio {
            return .danger
        }

        return self.ratio < LedgerPolicy.comfortableRemainingRatio ? .warning : .comfortable
    }
}
