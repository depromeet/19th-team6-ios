import SwiftUI

import DesignSystem
import FeatureUtils

// MARK: - CalendarDayCell

/// 홈 캘린더의 날짜 한 칸. 날짜 표시와 그날 지출·수입을 위아래로 그린다.
struct CalendarDayCell: View {

    /// 오늘을 기준으로 한 날짜의 때. 날짜 표시 모양을 정한다.
    enum Period {

        /// 지난 날. 목표를 지켰으면 초록 원, 넘겼으면 분홍 물결이고, 달성 여부를 모르면 배경이 없다.
        case past

        /// 오늘. 달성 여부와 상관없이 회색 원이다.
        case today

        /// 미래. 점선 원이고 금액은 보이지 않는다.
        case future
    }

    /// 날짜(일).
    let day: Int

    /// 지난 날인지 오늘인지 미래인지.
    let period: Period

    /// 하루 목표를 지켰는지. 불러오기 전이거나 목표를 정하지 않은 달이면 `nil`이다.
    let isAchieved: Bool?

    /// 고른 날짜인지. 고르면 날짜 표시 안쪽에 테두리를 두른다.
    let isSelected: Bool

    /// 그날의 지출과 수입 합계(원). 불러오기 전이면 `nil`.
    let total: (expense: Int, income: Int)?

    var body: some View {
        VStack(spacing: .s6) {
            self.badge
                .frame(width: Layout.badgeSize, height: Layout.badgeSize)

            if self.period != .future, let total = self.total {
                self.amounts(expense: total.expense, income: total.income)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: Layout.height, alignment: .top)
    }

    /// 지출과 수입. 0원인 줄은 보이지 않고, 목표를 넘긴 날의 지출은 빨갛다.
    private func amounts(expense: Int, income: Int) -> some View {
        VStack(spacing: Layout.amountSpacing) {
            if expense > 0 {
                Text(AmountFormat.expense(expense))
                    .typography(.caption3, weight: .medium)
                    .foregroundStyle(self.isAchieved == false ? .textIconDanger : .textIconSecondary)
            }

            if income > 0 {
                Text(AmountFormat.compactIncome(income))
                    .typography(.caption3, weight: .medium)
                    .foregroundStyle(.brand600)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(Layout.amountMinimumScale)
    }

    /// 날짜 표시.
    @ViewBuilder
    private var badge: some View {
        switch (self.period, self.isAchieved) {
        case (.today, _):
            self.dayText(color: .textIconPrimaryBk)
                .background(.bgSecondary, in: Circle())
                .overlay { self.selectionBorder(Circle(), color: .borderStrong) }
        case (.past, true?):
            self.dayText(color: .textIconPrimaryBk)
                .background(.brand200, in: Circle())
                .overlay { self.selectionBorder(Circle(), color: .brand500) }
        case (.past, false?):
            self.dayText(color: .textIconDanger)
                .background(.bgDangerSubtle, in: WavyBadgeShape())
                .overlay { self.selectionBorder(WavyBadgeShape(), color: .bgDanger) }
        case (.past, nil):
            self.dayText(color: .textIconPrimaryBk)
                .overlay { self.selectionBorder(Circle(), color: .borderStrong) }
        case (.future, _):
            self.dayText(color: .textIconTertiary)
                .overlay(Circle().strokeBorder(
                    .borderDefault,
                    style: StrokeStyle(lineWidth: Layout.lineWidth, dash: Layout.futureDash)
                ))
        }
    }

    /// 날짜 숫자. 날짜 표시 크기를 가득 채운다.
    private func dayText(color: Color) -> some View {
        Text("\(self.day)")
            .typography(.caption2, weight: .medium)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// 고른 날짜의 테두리. `shape` 안쪽으로만 그리고, 고르지 않았으면 없다.
    @ViewBuilder
    private func selectionBorder(_ shape: some Shape, color: Color) -> some View {
        if self.isSelected {
            // 선의 바깥쪽 절반은 잘리므로 두 배로 그린다.
            shape
                .stroke(color, lineWidth: Layout.lineWidth * 2)
                .clipShape(shape)
        }
    }
}

// MARK: - WavyBadgeShape

/// 목표를 넘긴 날의 물결 모양. 네 변의 가운데가 살짝 들어간다.
private struct WavyBadgeShape: Shape {

    /// Figma `date_state` 벡터의 크기. 아래 좌표가 이 크기 기준이다.
    private static let designSize: CGFloat = 31.9987

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: 15.999, y: 1.05859))
            path.addCurve(
                to: CGPoint(x: 28.709, y: 3.29004),
                control1: CGPoint(x: 20.161, y: -0.89087),
                control2: CGPoint(x: 25.2714, y: -0.147411)
            )
            path.addCurve(
                to: CGPoint(x: 30.9404, y: 15.999),
                control1: CGPoint(x: 32.1463, y: 6.72734),
                control2: CGPoint(x: 32.8894, y: 11.8372)
            )
            path.addCurve(
                to: CGPoint(x: 28.709, y: 28.709),
                control1: CGPoint(x: 32.89, y: 20.161),
                control2: CGPoint(x: 32.1466, y: 25.2714)
            )
            path.addCurve(
                to: CGPoint(x: 15.999, y: 30.9404),
                control1: CGPoint(x: 25.2714, y: 32.1466),
                control2: CGPoint(x: 20.161, y: 32.89)
            )
            path.addCurve(
                to: CGPoint(x: 3.29004, y: 28.709),
                control1: CGPoint(x: 11.8372, y: 32.8894),
                control2: CGPoint(x: 6.72734, y: 32.1463)
            )
            path.addCurve(
                to: CGPoint(x: 1.05859, y: 15.999),
                control1: CGPoint(x: -0.147411, y: 25.2714),
                control2: CGPoint(x: -0.89087, y: 20.161)
            )
            path.addCurve(
                to: CGPoint(x: 3.29004, y: 3.29004),
                control1: CGPoint(x: -0.890312, y: 11.8372),
                control2: CGPoint(x: -0.147235, y: 6.72731)
            )
            path.addCurve(
                to: CGPoint(x: 15.999, y: 1.05859),
                control1: CGPoint(x: 6.72731, y: -0.147235),
                control2: CGPoint(x: 11.8372, y: -0.890312)
            )
            path.closeSubpath()
        }
        .applying(
            CGAffineTransform(translationX: rect.minX, y: rect.minY)
                .scaledBy(x: rect.width / Self.designSize, y: rect.height / Self.designSize)
        )
    }
}

// MARK: - Layout

/// 날짜 칸의 Figma 값.
private enum Layout {

    static let height: CGFloat = 68
    static let badgeSize: CGFloat = 32

    static let lineWidth: CGFloat = 1
    static let futureDash: [CGFloat] = [2, 2]

    static let amountSpacing: CGFloat = -2
    static let amountMinimumScale: CGFloat = 0.8
}
