import SwiftUI

import DesignSystem
import FeatureUtils

// MARK: - CalendarDayCell

/// 홈 캘린더의 날짜 한 칸. 날짜 표시와 그날 지출·수입을 위아래로 그린다.
struct CalendarDayCell: View {

    /// 칸의 높이. 금액이 없는 칸도 같다.
    static let height: CGFloat = 68

    /// 날짜 숫자. 예: 12월 27일이면 27.
    let number: Int

    /// 칸에 보일 하루.
    let day: CalendarDay

    /// 고른 날짜인지.
    let isSelected: Bool

    var body: some View {
        VStack(spacing: .s6) {
            DateBadge(number: self.number, state: self.badgeState, isSelected: self.isSelected)

            if let record = self.day.record {
                self.amounts(record)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: Self.height, alignment: .top)
    }

    /// 날짜 표시의 상태.
    private var badgeState: DateBadge.State {
        switch self.day {
        case .future: .disabled
        case .today: .today
        case let .past(record):
            switch record?.isAchieved {
            case true?: .success
            case false?: .failed
            case nil: .empty
            }
        }
    }

    /// 지출과 수입. 0원인 줄은 보이지 않고, 목표를 넘긴 날의 지출은 빨갛다.
    private func amounts(_ record: CalendarDay.Record) -> some View {
        VStack(spacing: Layout.amountSpacing) {
            if record.expense > 0 {
                Text(AmountFormat.expense(record.expense))
                    .typography(.caption3, weight: .medium)
                    .foregroundStyle(record.isAchieved == false ? .textIconDanger : .textIconSecondary)
            }

            if record.income > 0 {
                Text(AmountFormat.compactIncome(record.income))
                    .typography(.caption3, weight: .medium)
                    .foregroundStyle(.brand600)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(Layout.amountMinimumScale)
    }
}

// MARK: - Layout

/// 날짜 칸의 Figma 값.
private enum Layout {

    static let amountSpacing: CGFloat = -2
    static let amountMinimumScale: CGFloat = 0.8
}
