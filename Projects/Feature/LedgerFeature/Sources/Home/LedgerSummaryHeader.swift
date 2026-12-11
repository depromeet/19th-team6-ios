import SwiftUI

import DesignSystem
import FeatureUtils

// MARK: - LedgerSummaryHeader

/// 홈 맨 위의 상단 바와 남은 금액 요약.
struct LedgerSummaryHeader: View {

    @Bindable var viewModel: LedgerHomeViewModel

    /// 목표 링크를 눌렀을 때.
    let onTapGoal: () -> Void

    /// 아직 없는 버튼을 눌렀을 때.
    let onTapUnavailable: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            self.topBar

            VStack(alignment: .leading, spacing: .s8) {
                self.summary
                self.gauge
                self.goalLink
            }
            .padding(.horizontal, .s16)
            .padding(.top, .s8)
            .padding(.bottom, .s16)
        }
        .background {
            UnevenRoundedRectangle(bottomLeadingRadius: 24, bottomTrailingRadius: 24)
                .fill(LinearGradient(
                    colors: [Color(red: 0.91, green: 0.94, blue: 0.93), .bgWt],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .shadow(color: .black.opacity(0.08), radius: 5, y: 4)
                // 상태바 영역까지 헤더 배경색을 이어 칠합니다.
                .overlay(alignment: .top) {
                    Color(red: 0.91, green: 0.94, blue: 0.93)
                        .frame(height: 400)
                        .offset(y: -400)
                }
        }
    }

    private var topBar: some View {
        HStack {
            Text("가계부")
                .typography(.body1, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)

            Spacer()

            HStack(spacing: 0) {
                IconButton(.bell, accessibilityLabel: "알림", action: self.onTapUnavailable)
                IconButton(.reportLine, accessibilityLabel: "통계", action: self.onTapUnavailable)
            }
        }
        .frame(height: 54)
        .padding(.horizontal, .s16)
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: .s4) {
            HStack {
                Text("\(self.viewModel.summaryPeriod.title) \(self.viewModel.isOverGoal ? "초과한" : "남은") 금액")
                    .typography(.caption1, weight: .medium)
                    .foregroundStyle(.textIconSecondary)

                Spacer()

                SegmentedControl(
                    selection: self.$viewModel.summaryPeriod,
                    options: SummaryPeriod.allCases,
                    size: .small
                ) { $0.title }
                    .fixedSize()
            }

            Text("\(AmountFormat.number(abs(self.viewModel.summaryRemaining)))원")
                .typography(.title1, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
                .contentTransition(.numericText())
                .animation(.easeOut(duration: 0.25), value: self.viewModel.summaryRemaining)
        }
    }

    private var gauge: some View {
        let percent = self.viewModel.remainingPercent
        let style = GaugeStyle(percent: percent)

        return GeometryReader { proxy in
            let width = proxy.size.width
            let fillWidth = width * CGFloat(percent) / 100

            VStack(alignment: .leading, spacing: .s4) {
                Text("\(percent)%")
                    .typography(.caption2, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryWt)
                    .padding(.horizontal, .s8)
                    .padding(.vertical, .s4)
                    .background(RoundedRectangle(cornerRadius: .r8).fill(style.bubble))
                    .overlay(alignment: .bottom) {
                        Triangle()
                            .fill(style.bubble)
                            .frame(width: 10, height: 4)
                            .offset(y: 4)
                    }
                    .fixedSize()
                    .alignmentGuide(.leading) { dimension in
                        let center = min(max(fillWidth, dimension.width / 2), width - dimension.width / 2)
                        return dimension.width / 2 - center
                    }

                ZStack(alignment: .leading) {
                    Capsule().fill(Color.bgSecondary)

                    if percent > 0 {
                        Capsule()
                            .fill(LinearGradient(colors: style.fill, startPoint: .leading, endPoint: .trailing))
                            .frame(width: max(fillWidth, 14))
                    }
                }
                .frame(height: 14)
            }
            .animation(.easeOut(duration: 0.3), value: percent)
        }
        .frame(height: 46)
    }

    private var goalLink: some View {
        HStack {
            Spacer()

            Button(action: self.onTapGoal) {
                HStack(spacing: .s4) {
                    Text(self.viewModel.summaryPeriod == .today ? "하루 목표" : "이달 목표")
                        .typography(.caption1, weight: .medium)
                        .foregroundStyle(.brand700)

                    Text("\(AmountFormat.number(self.viewModel.summaryGoal ?? 0))원")
                        .typography(.caption1, weight: .semibold)
                        .foregroundStyle(.brand800)

                    IconView(.chevronRight, size: .s18)
                        .foregroundStyle(.brand800)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.dsPress)
        }
    }
}

// MARK: - GaugeStyle

/// 남은 비율에 따른 게이지 색.
private struct GaugeStyle {

    let fill: [Color]
    let bubble: Color

    init(percent: Int) {
        switch percent {
        case 60...:
            self.fill = [Color(hex: 0x7DC8A7), Color(hex: 0x267968)]
            self.bubble = Color(hex: 0x267968)
        case 40 ..< 60:
            self.fill = [Color(hex: 0xF7C948), Color(hex: 0xE5A50A)]
            self.bubble = Color(hex: 0xC98A00)
        case 20 ..< 40:
            self.fill = [Color(hex: 0xFFA45C), Color(hex: 0xF2711C)]
            self.bubble = Color(hex: 0xE0650F)
        default:
            self.fill = [Color(hex: 0xFF8A8A), Color(hex: 0xE5484D)]
            self.bubble = Color(hex: 0xE5484D)
        }
    }
}

private extension Color {

    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

// MARK: - Triangle

/// 말풍선 아래 꼬리.
private struct Triangle: Shape {

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
