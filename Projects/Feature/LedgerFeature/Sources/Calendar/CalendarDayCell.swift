import SwiftUI

import DesignSystem
import FeatureUtils

// MARK: - CalendarDayCell

/// 홈 캘린더의 날짜 한 칸. 날짜 표시와 그날 지출·수입을 위아래로 그린다.
struct CalendarDayCell: View {

    /// 날짜 숫자. 예: 12월 27일이면 27.
    let number: Int

    /// 칸에 보일 하루.
    let day: CalendarDay

    /// 고른 날짜인지. 고르면 날짜 표시 안쪽에 테두리를 두른다. 미래는 고를 수 없어 두르지 않는다.
    let isSelected: Bool

    var body: some View {
        VStack(spacing: .s6) {
            self.badge
                .frame(width: Layout.badgeSize, height: Layout.badgeSize)

            if let record = self.day.record {
                self.amounts(record)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: Layout.height, alignment: .top)
    }

    /// 날짜 표시.
    @ViewBuilder
    private var badge: some View {
        switch self.day {
        case let .past(record):
            self.badge(style: BadgeStyle(isAchieved: record?.isAchieved))
        case .today:
            self.badge(style: .today)
        case .future:
            self.numberText(color: .textIconTertiary)
                .overlay(Circle().strokeBorder(
                    .borderDefault,
                    style: StrokeStyle(lineWidth: Layout.lineWidth, dash: Layout.futureDash)
                ))
        }
    }

    /// `style`대로 그린 지난 날과 오늘의 날짜 표시. 테두리는 도형 안쪽에만 그린다.
    private func badge(style: BadgeStyle) -> some View {
        self.numberText(color: style.numberColor)
            .background(style.fillColor, in: style.shape)
            .overlay {
                if self.isSelected {
                    // 선의 바깥쪽 절반은 잘리므로 두 배로 그린다.
                    style.shape
                        .stroke(style.selectionColor, lineWidth: Layout.lineWidth * 2)
                        .clipShape(style.shape)
                }
            }
    }

    /// 날짜 숫자. 날짜 표시 크기를 가득 채운다.
    private func numberText(color: Color) -> some View {
        Text("\(self.number)")
            .typography(.caption2, weight: .medium)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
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

// MARK: - BadgeStyle

/// 지난 날과 오늘의 날짜 표시 모양과 색.
private struct BadgeStyle {

    /// 배경과 고른 날짜 테두리의 모양.
    let shape: AnyShape

    /// 날짜 숫자 색.
    let numberColor: Color

    /// 배경색.
    let fillColor: Color

    /// 고른 날짜의 테두리 색.
    let selectionColor: Color

    /// 오늘. 달성 여부와 상관없이 회색 원이다.
    static let today = BadgeStyle(
        shape: AnyShape(Circle()),
        numberColor: .textIconPrimaryBk,
        fillColor: .bgSecondary,
        selectionColor: .borderStrong
    )
}

private extension BadgeStyle {

    /// 지난 날. 목표를 지켰으면 초록 원, 넘겼으면 분홍 물결이고, 달성 여부를 모르면 배경이 없다.
    init(isAchieved: Bool?) {
        switch isAchieved {
        case true?:
            self.init(
                shape: AnyShape(Circle()),
                numberColor: .textIconPrimaryBk,
                fillColor: .brand200,
                selectionColor: .brand500
            )
        case false?:
            self.init(
                shape: AnyShape(FourCirclesShape()),
                numberColor: .textIconDanger,
                fillColor: .bgDangerSubtle,
                selectionColor: .bgDanger
            )
        case nil:
            self.init(
                shape: AnyShape(Circle()),
                numberColor: .textIconPrimaryBk,
                fillColor: .clear,
                selectionColor: .borderStrong
            )
        }
    }
}

// MARK: - FourCirclesShape

/// 네 모서리에 놓은 같은 크기의 원 네 개를 합친 물결 모양. 네 변의 가운데가 살짝 들어간다.
private struct FourCirclesShape: Shape {

    /// 전체 크기에 대한 원 지름의 비율. Figma `date_state` 벡터에서 잰 값이다.
    private static let diameterRatio: CGFloat = 0.702

    func path(in rect: CGRect) -> Path {
        let size = CGSize(width: rect.width * Self.diameterRatio, height: rect.height * Self.diameterRatio)
        let origins = [
            CGPoint(x: rect.minX, y: rect.minY),
            CGPoint(x: rect.maxX - size.width, y: rect.minY),
            CGPoint(x: rect.minX, y: rect.maxY - size.height),
            CGPoint(x: rect.maxX - size.width, y: rect.maxY - size.height)
        ]

        return origins.reduce(Path()) { path, origin in
            path.union(Path(ellipseIn: CGRect(origin: origin, size: size)))
        }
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
