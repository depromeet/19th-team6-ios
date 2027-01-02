import SwiftUI

import DesignSystem
import FeatureUtils

// MARK: - BudgetSummaryCard

/// Figma `budget_summary`. 오늘과 이번 달의 목표 대비 지출을 보여 주는 카드. 상단 바 바로 아래에 화면 너비로 붙는다.
/// 목표를 누르면 목표 금액 설정 시트를 띄운다.
struct BudgetSummaryCard: View {

    /// 카드의 모양. 상단 바와 이어지도록 아래 모서리만 둥글다.
    private static let shape = UnevenRoundedRectangle(
        bottomLeadingRadius: Radius.r20.rawValue,
        bottomTrailingRadius: Radius.r20.rawValue
    )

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
        .frame(maxWidth: .infinity, minHeight: Layout.height)
        .background {
            Self.shape
                .fill(.bgWt)
                // 아래로 당겨도 상단 바와 카드 사이에 화면 배경이 비치지 않게 위로 늘린다.
                .padding(.top, -Layout.overscrollHeight)
                .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
        }
        .sheet(isPresented: self.$isGoalSheetPresented) {
            BudgetGoalSheet(month: self.viewModel.currentMonth, amount: self.viewModel.currentBudgetAmount) { budget in
                try await self.viewModel.saveBudget(budget)
                self.showToast("목표 금액을 변경했어요")
            }
        }
    }

    /// 카드의 내용. 왼쪽에 토글, 금액, 게이지, 오른쪽에 말하는 캐릭터를 놓는다.
    private func content(_ summary: BudgetSummary) -> some View {
        VStack(alignment: .leading, spacing: .s12) {
            self.periodToggle
            self.amount(summary)

            VStack(spacing: .s4) {
                BudgetGauge(summary: summary)
                self.gaugeCaption(summary)
            }
        }
        .padding([.leading, .vertical], .s16)
        .padding(.trailing, Layout.contentTrailing)
        .background(alignment: .bottomTrailing) {
            Image(decorative: "budget_character", bundle: .module)
        }
        .clipShape(Self.shape)
        .overlay(alignment: .topTrailing) {
            SpeechTooltip(
                summary.ratioText,
                color: summary.level.tooltipColor,
                textColor: summary.level.tooltipTextColor
            )
            .padding(.top, Layout.tooltipTop)
            .padding(.trailing, Layout.tooltipTrailing)
        }
    }

    /// 오늘과 이번 달을 바꾸는 토글.
    private var periodToggle: some View {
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

    /// 남거나 넘은 금액과 그 제목. 넘은 금액은 빨갛다.
    private func amount(_ summary: BudgetSummary) -> some View {
        let difference = self.isRevealed ? summary.difference : 0

        return VStack(alignment: .leading, spacing: .s2) {
            Text(summary.title)
                .typography(.caption1, weight: .semibold)
                .foregroundStyle(.textIconSecondary)

            Text("\(AmountFormat.number(difference))원")
                .typography(.title3, weight: .semibold)
                .foregroundStyle(summary.isOver ? .textIconDanger : .textIconPrimaryBk)
                .minimumScaleFactor(Layout.textMinimumScale)
                .contentTransition(.numericText(value: Double(difference)))
                .dsAnimation(.amountChange, value: difference)
        }
        .lineLimit(1)
    }

    /// 게이지 아래의 소비 금액과 목표 금액.
    private func gaugeCaption(_ summary: BudgetSummary) -> some View {
        HStack(spacing: .s8) {
            Text("\(AmountFormat.number(summary.spent))원 소비")
                .typography(.caption1, weight: .semibold)
                .foregroundStyle(summary.level.textColor)

            Spacer(minLength: 0)

            self.goalButton(summary.goal)
        }
        .lineLimit(1)
        .minimumScaleFactor(Layout.textMinimumScale)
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
                        .typography(.caption1, weight: goal == nil ? .medium : .semibold)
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

/// 남은 비율을 채운 막대. 목표를 넘으면 왼쪽 끝에서 넘은 비율만큼 옅어지는 막대를 그린다.
private struct BudgetGauge: View {

    /// 비율, 색, 초과 여부를 정하는 값.
    let summary: BudgetSummary

    /// 막대 전체 너비.
    @State private var trackWidth: CGFloat = 0

    var body: some View {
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
            .dsAnimation(.amountChange, value: self.summary)
            // 비율은 말풍선이 읽어 준다.
            .accessibilityHidden(true)
    }

    /// 채운 막대의 너비. 넘은 비율이 100%보다 커도 막대를 벗어나지 않는다.
    private var fillWidth: CGFloat {
        max(self.trackWidth * min(self.summary.ratio, 1), Layout.trackHeight)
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

    /// 말풍선 문구. 비율의 1% 아래는 버린다. 예: `0.43` → "43% 남음", `0.12` → "12% 오버". 목표를 정하지 않았으면 비율 대신 안내한다.
    var ratioText: String {
        guard self.goal != nil else {
            return "목표를 설정해 주세요"
        }

        // `Int(ratio * 100)`은 0.58을 57로 만들 때가 있어 퍼센트 포맷으로 버린다.
        let percent = self.ratio.formatted(.percent.precision(.fractionLength(0)).rounded(rule: .down))
        return "\(percent) \(self.isOver ? "오버" : "남음")"
    }
}

private extension BudgetSummary.Level {

    /// 게이지 색.
    var fillColor: Color {
        switch self {
        case .comfortable: .brand500
        case .warning: .bgWarning
        case .danger: .bgDanger
        case .noGoal: .bgDisabled
        }
    }

    /// 말풍선 색.
    var tooltipColor: Color {
        switch self {
        case .comfortable: .brand600
        case .warning: .bgWarning
        case .danger: .bgDanger
        case .noGoal: .bgBk
        }
    }

    /// 말풍선 글자색. 노란 말풍선만 어두운 글자를 쓴다.
    var tooltipTextColor: Color {
        switch self {
        case .warning: .textIconPrimaryBk
        case .comfortable, .danger, .noGoal: .textIconPrimaryWt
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

    static let height: CGFloat = 174
    static let overscrollHeight: CGFloat = 1000

    static let contentTrailing: CGFloat = 154
    static let textMinimumScale: CGFloat = 0.6

    static let tooltipTop: CGFloat = 18
    static let tooltipTrailing: CGFloat = 81

    static let trackHeight: CGFloat = 8
    static let dotSize: CGFloat = 4

    static let overColor = Color(red: 0xF4 / 255, green: 0x6B / 255, blue: 0x6E / 255)
}
