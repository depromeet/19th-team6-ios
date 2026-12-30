import SwiftUI

import DesignSystem
import FeatureUtils

// MARK: - BudgetSummaryCard

/// 오늘과 이번 달의 목표 대비 지출을 보여 주는 카드. 목표를 누르면 목표 금액 설정 시트를 띄운다.
struct BudgetSummaryCard: View {

    /// 홈 상태.
    let viewModel: LedgerHomeViewModel

    /// 오늘과 이번 달 중 보고 있는 것.
    @State private var period: BudgetSummary.Period = .today

    /// 목표 금액 설정 시트를 띄웠는지.
    @State private var isGoalSheetPresented = false

    /// 맨 위 금액을 실제 값으로 보일지. 처음 불러온 금액이 0에서 올라가도록, 내용이 나타나기 전에는 `false`다.
    @State private var isRevealed = false

    /// 토스트를 띄운다.
    @Environment(\.showToast) private var showToast

    var body: some View {
        Group {
            switch self.viewModel.budgetSummaryLoadState(for: self.period) {
            case .loading:
                LoadingNotice()
            case .failed:
                LoadFailureNotice(message: "예산을 불러오지 못했어요") {
                    Task { await self.viewModel.loadIfNeeded() }
                }
            case let .loaded(summary):
                self.content(summary)
                    .onAppear { self.isRevealed = true }
            }
        }
        .padding(.s16)
        .background {
            RoundedRectangle(cornerRadius: .r20)
                .fill(.bgWt)
                .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
        }
        .sheet(isPresented: self.$isGoalSheetPresented) {
            BudgetGoalSheet(month: self.viewModel.currentMonth, amount: self.viewModel.currentBudgetAmount) { budget in
                try await self.viewModel.saveBudget(budget)
                self.showToast("목표 금액을 변경했어요")
            }
        }
    }

    /// 카드의 내용. 금액과 토글, 게이지, 소비와 목표.
    private func content(_ summary: BudgetSummary) -> some View {
        let difference = self.isRevealed ? summary.difference : 0

        return VStack(spacing: .s12) {
            HStack(alignment: .top, spacing: .s8) {
                VStack(alignment: .leading, spacing: .s4) {
                    Text(summary.title)
                        .typography(.caption1, weight: .semibold)
                        .foregroundStyle(.textIconSecondary)

                    Text(summary.amountText(for: difference))
                        .typography(.title3, weight: .semibold)
                        .foregroundStyle(.textIconPrimaryBk)
                        .minimumScaleFactor(Layout.amountMinimumScale)
                        .contentTransition(.numericText(value: Double(difference)))
                        .dsAnimation(.amountChange, value: difference)
                }
                .lineLimit(1)

                Spacer(minLength: 0)

                SegmentedControl(
                    selection: self.$period,
                    options: BudgetSummary.Period.allCases,
                    size: .small,
                    style: .brand
                ) { period in
                    switch period {
                    case .today: "오늘"
                    case .month: "이달"
                    }
                }
                .fixedSize()
            }

            VStack(spacing: .s4) {
                BudgetGauge(summary: summary)

                HStack(spacing: .s16) {
                    Text("\(AmountFormat.number(summary.spent))원 소비")
                        .typography(.caption1, weight: .semibold)
                        .foregroundStyle(summary.level.textColor)

                    Spacer(minLength: 0)

                    self.goalButton(summary.goal)
                }
                .lineLimit(1)
            }
        }
    }

    /// 목표 금액. 목표를 정하지 않았으면 "입력하기"다. 누르면 목표 금액 설정 시트를 띄운다.
    private func goalButton(_ goal: Int?) -> some View {
        Button {
            self.isGoalSheetPresented = true
        } label: {
            HStack(spacing: 0) {
                HStack(spacing: .s4) {
                    Text("목표")
                        .typography(.caption1, weight: .medium)

                    Text(goal.map { "\(AmountFormat.number($0))원" } ?? "입력하기")
                        .typography(.caption1, weight: .semibold)
                }

                IconView(.chevronRight, size: .s16)
            }
            .foregroundStyle(.textIconSecondary)
            .contentShape(Rectangle())
        }
        .buttonStyle(.dsPlain)
        .accessibilityHint("목표 금액을 정해요")
    }
}

// MARK: - BudgetGauge

/// 남은 비율을 채운 막대와 말풍선. 목표를 넘으면 왼쪽 끝에서 넘은 비율만큼 옅어지는 막대를 그린다.
private struct BudgetGauge: View {

    /// 비율, 색, 초과 여부를 정하는 값.
    let summary: BudgetSummary

    /// 막대 전체 너비.
    @State private var trackWidth: CGFloat = 0

    /// 말풍선 너비.
    @State private var bubbleWidth: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: .s4) {
            self.tooltip

            Capsule()
                .fill(.bgSecondary)
                .frame(height: Layout.trackHeight)
                .overlay(alignment: .leading) { self.fill }
                .clipShape(Capsule())
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.size.width
                } action: { width in
                    self.trackWidth = width
                }
        }
        .dsAnimation(.amountChange, value: self.summary)
        .accessibilityElement(children: .combine)
    }

    /// 채운 막대의 너비. 넘은 비율이 100%보다 커도 막대를 벗어나지 않는다.
    private var fillWidth: CGFloat {
        max(self.trackWidth * min(self.summary.ratio, 1), Layout.trackHeight)
    }

    /// 끝 점의 가운데 위치. 목표를 넘으면 남은 게 없으므로 왼쪽 끝이다.
    private var dotCenter: CGFloat {
        (self.summary.isOver ? Layout.trackHeight : self.fillWidth) - Layout.trackHeight / 2
    }

    /// 말풍선. 끝 점을 가리키고, 막대 양 끝을 벗어나지 않는다.
    private var tooltip: some View {
        ZStack(alignment: .topLeading) {
            Text(self.summary.ratioText)
                .typography(.caption2, weight: .semibold)
                .foregroundStyle(.textIconPrimaryWt)
                // 막대가 움직이는 동안 이전 문구와 겹쳐 보이지 않게 바로 바꾼다.
                .contentTransition(.identity)
                .lineLimit(1)
                .padding(.horizontal, .s8)
                .padding(.vertical, .s6)
                .background(self.summary.level.fillColor, in: Capsule())
                .fixedSize()
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.size.width
                } action: { width in
                    self.bubbleWidth = width
                }
                // 말풍선이 움직이는 동안 문구가 함께 움직이게 한다.
                .geometryGroup()
                .offset(x: min(
                    max(self.dotCenter - self.bubbleWidth / 2, 0),
                    max(self.trackWidth - self.bubbleWidth, 0)
                ))

            TooltipPointer()
                .fill(self.summary.level.fillColor)
                .frame(width: Layout.pointerWidth, height: Layout.pointerHeight)
                .offset(x: self.pointerCenter - Layout.pointerWidth / 2, y: Layout.bubbleHeight)
        }
        .frame(height: Layout.bubbleHeight + Layout.pointerHeight, alignment: .topLeading)
        .compositingGroup()
        .shadow(color: .black.opacity(0.08), radius: 2, y: 1)
    }

    /// 말풍선 꼬리의 가운데 위치. 말풍선의 둥근 모서리에 걸리지 않게 양 끝에서 띄운다.
    private var pointerCenter: CGFloat {
        let inset = Space.s12.rawValue + Layout.pointerWidth / 2
        return min(max(self.dotCenter, inset), max(self.trackWidth - inset, inset))
    }

    /// 채운 막대와 끝 점.
    private var fill: some View {
        ZStack(alignment: self.summary.isOver ? .leading : .trailing) {
            if self.summary.isOver {
                Rectangle()
                    .fill(LinearGradient(
                        colors: [Layout.overColor, Layout.overColor.opacity(0.5)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ))
            } else {
                Capsule()
                    .fill(self.summary.level.fillColor)
            }

            Circle()
                .fill(.bgWt)
                .frame(width: Layout.dotSize, height: Layout.dotSize)
                .frame(width: Layout.trackHeight, height: Layout.trackHeight)
                .background(self.summary.level.fillColor, in: Circle())
        }
        .frame(width: self.fillWidth)
    }
}

// MARK: - TooltipPointer

/// 말풍선 아래에 붙는 뒤집힌 삼각형.
private struct TooltipPointer: Shape {

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            path.closeSubpath()
        }
    }
}

// MARK: - 문구와 색

private extension BudgetSummary {

    /// 카드 제목. 예: "오늘 남은 금액", "이번 달 초과 금액".
    var title: String {
        let periodText = switch self.period {
        case .today: "오늘"
        case .month: "이번 달"
        }

        return "\(periodText) \(self.isOver ? "초과" : "남은") 금액"
    }

    /// 남거나 넘은 금액 `amount`원의 문구. 예: "26,500원", "1,200원 더 쓰는 중".
    func amountText(for amount: Int) -> String {
        "\(AmountFormat.number(amount))원\(self.isOver ? " 더 쓰는 중" : "")"
    }

    /// 말풍선 문구. 비율의 1% 아래는 버린다. 예: `0.43` → "43% 남음", `0.12` → "12% 오버". 목표를 정하지 않았으면 비율 대신 안내한다.
    var ratioText: String {
        guard self.goal != nil else {
            return "목표를 설정해주세요"
        }

        // `Int(ratio * 100)`은 0.58을 57로 만들 때가 있어 퍼센트 포맷으로 버린다.
        let percent = self.ratio.formatted(.percent.precision(.fractionLength(0)).rounded(rule: .down))
        return "\(percent) \(self.isOver ? "오버" : "남음")"
    }
}

private extension BudgetSummary.Level {

    /// 게이지와 말풍선 색.
    var fillColor: Color {
        switch self {
        case .comfortable: .brand500
        case .warning: .bgWarning
        case .danger: .bgDanger
        case .noGoal: .bgDisabled
        }
    }

    /// 소비 금액 글자색.
    var textColor: Color {
        switch self {
        case .comfortable, .noGoal: .brand700
        case .warning: .textIconWarning
        case .danger: .textIconDanger
        }
    }
}

// MARK: - Layout

/// 예산 요약 카드의 Figma 값.
private enum Layout {

    static let amountMinimumScale: CGFloat = 0.6

    static let trackHeight: CGFloat = 8
    static let dotSize: CGFloat = 4

    static let bubbleHeight: CGFloat = 28
    static let pointerWidth: CGFloat = 10
    static let pointerHeight: CGFloat = 4

    static let overColor = Color(red: 0xF4 / 255, green: 0x6B / 255, blue: 0x6E / 255)
}
