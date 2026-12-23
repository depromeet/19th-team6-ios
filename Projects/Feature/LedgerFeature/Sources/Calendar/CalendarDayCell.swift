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

        /// 지난 날, 목표를 지킴. 민트 둥근 사각 + 숫자.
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

    /// 고른 날짜인지. 고르면 날짜 표시 모양을 따라 바깥에 링을 두른다.
    let isSelected: Bool

    /// 그날의 합계와 달성 결과. 불러오기 전이면 `nil`.
    let achievement: DailyAchievement?

    var body: some View {
        VStack(spacing: .s2) {
            self.badge
                .frame(width: Layout.badgeSize, height: Layout.badgeSize)
                .overlay {
                    if self.isSelected {
                        self.selectionRing
                    }
                }

            if self.style != .future, let achievement = self.achievement {
                VStack(spacing: 0) {
                    Text(AmountFormat.expense(achievement.expense))
                        .typography(.caption3, weight: .medium)
                        .foregroundStyle(.textIconSecondary)

                    if achievement.income > 0 {
                        Text(AmountFormat.compactIncome(achievement.income))
                            .typography(.caption3, weight: .semibold)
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
                .typography(.caption1, weight: .semibold)
                .foregroundStyle(.textIconPrimaryWt)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Circle().fill(.textIconPrimaryBk))
        case .achieved:
            Text("\(self.day)")
                .typography(.caption1, weight: .semibold)
                .foregroundStyle(.brand800)
                .frame(width: Layout.achievedShapeSize, height: Layout.achievedShapeSize)
                .background(RoundedRectangle(cornerRadius: .r8).fill(.brand200))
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

    /// 고른 날짜의 링. 날짜 표시 모양에서 2pt 띄운 선이라, 둥근 사각인 달성 칸은 둥근 사각, 나머지는 원이다.
    @ViewBuilder
    private var selectionRing: some View {
        switch self.style {
        case .achieved:
            RoundedRectangle(cornerRadius: .r12)
                .stroke(.textIconPrimaryBk, lineWidth: Layout.selectionLineWidth)
                .frame(width: Layout.achievedRingSize, height: Layout.achievedRingSize)
        case .today, .past, .future:
            Circle()
                .stroke(.textIconPrimaryBk, lineWidth: Layout.selectionLineWidth)
                .frame(width: Layout.circleRingSize, height: Layout.circleRingSize)
        }
    }
}

// MARK: - Layout

/// 날짜 칸의 Figma 값.
private enum Layout {

    static let badgeSize: CGFloat = 32
    static let achievedShapeSize: CGFloat = 28

    static let selectionLineWidth: CGFloat = 1.5
    static let circleRingSize: CGFloat = 37.5
    static let achievedRingSize: CGFloat = 33.5

    static let futureLineWidth: CGFloat = 1
    static let futureDash: [CGFloat] = [2, 2]

    static let amountMinimumScale: CGFloat = 0.8
}
