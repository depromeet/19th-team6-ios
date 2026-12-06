import SwiftUI

import BudgetDomain
import DesignSystem
import FeatureUtils

// MARK: - CalendarDayCell

/// 홈 캘린더의 날짜 한 칸. 날짜 표시와 그날 지출·수입을 위아래로 그린다.
struct CalendarDayCell: View {

    /// 날짜 표시 모양.
    enum Style {

        /// 오늘. 검은 원 + 흰 숫자.
        case today

        /// 지난 날, 목표를 지킴. 초록 체크.
        case achieved

        /// 지난 날, 목표를 넘김(또는 목표가 없음). 회색 원 + 숫자.
        case past

        /// 미래. 점선 원 + 회색 숫자. 금액은 보이지 않는다.
        case future
    }

    /// 날짜(일).
    let day: Int

    /// 날짜 표시 모양.
    let style: Style

    /// 고른 날짜인지. 오늘이 아닌 날을 고르면 날짜 표시 둘레에 테두리를 두른다.
    let isSelected: Bool

    /// 그날 요약. 불러오기 전이면 `nil`.
    let summary: DailyAchievement?

    var body: some View {
        VStack(spacing: .s4) {
            self.badge
                .frame(width: Layout.badgeSize, height: Layout.badgeSize)
                .padding(.s2)
                .overlay {
                    if self.isSelected, self.style != .today {
                        Circle().strokeBorder(.textIconPrimaryBk, lineWidth: Layout.selectionLineWidth)
                    }
                }

            if self.style != .future, let summary = self.summary?.summary {
                VStack(spacing: 0) {
                    Text(AmountFormat.expense(summary.expense))
                        .typography(.caption3)
                        .foregroundStyle(.textIconSecondary)

                    if summary.income > 0 {
                        Text(AmountFormat.compactIncome(summary.income))
                            .typography(.caption3, weight: .medium)
                            .foregroundStyle(.brand600)
                    }
                }
                .lineLimit(1)
                .minimumScaleFactor(Layout.amountMinimumScale)
            }
        }
        .frame(maxWidth: .infinity, alignment: .top)
    }

    /// 날짜 표시.
    @ViewBuilder
    private var badge: some View {
        switch self.style {
        case .today:
            Text("\(self.day)")
                .typography(.body3, weight: .semibold)
                .foregroundStyle(.textIconPrimaryWt)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Circle().fill(.textIconPrimaryBk))
        case .achieved:
            IconView(.achievedCheck, size: .s32)
        case .past:
            Text("\(self.day)")
                .typography(.caption1, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Circle().fill(.bgSecondary))
        case .future:
            Text("\(self.day)")
                .typography(.caption1, weight: .medium)
                .foregroundStyle(.textIconTertiary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(Circle().strokeBorder(
                    .borderDefault,
                    style: StrokeStyle(lineWidth: Layout.futureLineWidth, dash: Layout.futureDash)
                ))
        }
    }
}

// MARK: - Layout

/// 날짜 칸의 Figma 값.
private enum Layout {

    static let badgeSize: CGFloat = 32
    static let selectionLineWidth: CGFloat = 1.5

    static let futureLineWidth: CGFloat = 1
    static let futureDash: [CGFloat] = [2, 2]

    static let amountMinimumScale: CGFloat = 0.8
}
