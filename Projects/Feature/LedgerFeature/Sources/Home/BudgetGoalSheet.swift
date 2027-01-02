import SwiftUI

import BudgetDomain
import DesignSystem
import FeatureUtils
import FoundationExtension

// MARK: - BudgetGoalSheet

/// 이달 목표를 입력받는 바텀시트. 입력하는 동안 하루 목표를 같이 보여 준다.
struct BudgetGoalSheet: View {

    /// 목표를 정할 달.
    let month: YearMonth

    /// "변경하기"를 누르면 입력한 목표를 받아 저장한다. 끝나면 시트를 닫고, 에러를 던지면 입력을 둔 채 안내한다.
    let onSave: (MonthlyBudget) async throws -> Void

    /// 입력한 금액(원). 비우면 0이다.
    @State private var amount: Int

    /// 저장하는 중인지. 두 번 저장하지 않게 버튼을 막는다.
    @State private var isSaving = false

    /// 시트 위에 띄우는 토스트. 앱 전체 토스트는 시트 뒤에 가려져서 따로 둔다.
    @State private var toasts: [ToastItem] = []

    /// 금액 칸이 키보드를 받았는지.
    @FocusState private var isAmountFocused: Bool

    /// 시트를 닫는다.
    @Environment(\.dismiss) private var dismiss

    /// 지금 목표 `amount`를 채운 시트를 만든다. 목표를 정하지 않았으면 `nil`을 넘긴다.
    init(month: YearMonth, amount: Int?, onSave: @escaping (MonthlyBudget) async throws -> Void) {
        self.month = month
        self.onSave = onSave
        self._amount = State(initialValue: amount ?? 0)
    }

    var body: some View {
        LedgerSheet(title: "이달 목표 설정") {
            VStack(spacing: .s12) {
                VStack(alignment: .leading, spacing: .s8) {
                    self.amountField

                    if self.hasReachedMaximumAmount {
                        Text(LedgerPolicy.maximumAmountMessage)
                            .typography(.caption2, weight: .medium)
                            .foregroundStyle(.textIconDanger)
                    }
                }

                self.calculation
                self.notice
            }

            Button("변경하기") {
                Task { await self.save() }
            }
            .buttonStyle(.ds(.primary))
            .disabled(self.amount == 0 || self.isSaving)
        }
        .toastStack(self.$toasts)
    }

    /// 입력한 금액으로 만든 목표. 하루 목표를 보여 주고 저장할 때 쓴다.
    private var budget: MonthlyBudget {
        MonthlyBudget(month: self.month, amount: self.amount)
    }

    /// 금액이 최댓값에 닿았는지. 더 큰 금액은 입력할 수 없다고 안내할 때 쓴다.
    private var hasReachedMaximumAmount: Bool {
        self.amount >= LedgerPolicy.maximumAmount
    }

    /// 시트 위에 토스트를 띄우는 함수. 시트 안의 금액 칸도 `@Environment(\.showToast)`로 꺼내 쓴다.
    private var showToast: ShowToastAction {
        ShowToastAction { [toasts = self.$toasts] item in
            toasts.wrappedValue.append(item)
        }
    }

    /// 금액 칸. 칸 어디를 눌러도 키보드가 올라온다.
    private var amountField: some View {
        HStack(spacing: .s2) {
            AmountTextField(amount: self.$amount, maximumAmount: LedgerPolicy.maximumAmount)
                .typography(.body3, weight: .semibold)
                .focused(self.$isAmountFocused)
                .accessibilityLabel("이달 목표 금액")

            Text("원")
                .typography(.body2, weight: .medium)
        }
        .foregroundStyle(.textIconPrimaryBk)
        .inputFieldStyle(
            isFocused: self.isAmountFocused,
            showsClearButton: self.amount != 0,
            isInvalid: self.hasReachedMaximumAmount
        ) {
            self.isAmountFocused = true
        } onClear: {
            self.amount = 0
        }
    }

    /// 이달 목표 ÷ 그 달 일수 = 하루 목표.
    private var calculation: some View {
        HStack(spacing: .s4) {
            self.calculationColumn("이달 목표", value: "\(AmountFormat.number(self.amount))원")
            IconView(.divide, size: .s16)
            self.calculationColumn("\(self.month.month)월", value: "\(self.month.numberOfDays)일")
            IconView(.equal, size: .s16)
            self.calculationColumn(
                "하루 목표",
                value: "\(AmountFormat.number(self.budget.dailyGoal))원",
                isHighlighted: true
            )
        }
        .foregroundStyle(.textIconPrimaryBk)
        .padding(.horizontal, .s12)
        .padding(.vertical, .s16)
        .background(.bgPrimary, in: .rect(cornerRadius: .r12))
    }

    /// 계산식의 한 칸. 이름 아래에 값을 둔다. 강조하면 둘 다 브랜드 색이다.
    private func calculationColumn(
        _ label: String,
        value: String,
        isHighlighted: Bool = false
    ) -> some View {
        VStack(spacing: .s2) {
            Text(label)
                .typography(.caption2, weight: .medium)
                .foregroundStyle(isHighlighted ? Color.brand600 : Color.textIconSecondary)

            Text(value)
                .typography(.body3, weight: .semibold)
                .foregroundStyle(isHighlighted ? Color.brand600 : Color.textIconPrimaryBk)
                .minimumScaleFactor(Layout.valueMinimumScale)
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity)
    }

    /// 목표가 적용되는 범위 안내.
    private var notice: some View {
        HStack(spacing: .s2) {
            IconView(.infoFill, size: .s16)

            Text("변경하면 \(self.month.month)월 모든 날짜에 적용돼요")
                .typography(.caption2, weight: .medium)
        }
        .foregroundStyle(.textIconTertiary)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 입력한 금액을 저장하고 시트를 닫는다. 실패하면 입력을 그대로 두고 안내한다.
    private func save() async {
        self.isSaving = true
        defer { self.isSaving = false }

        do {
            try await self.onSave(self.budget)
            self.dismiss()
        } catch {
            self.showToast("목표를 저장하지 못했어요. 다시 시도해 주세요", kind: .failure)
        }
    }
}

// MARK: - Layout

/// 목표 금액 설정 시트의 Figma 값.
private enum Layout {

    static let valueMinimumScale: CGFloat = 0.6
}

#Preview {
    BudgetGoalSheet(month: YearMonth(containing: Date()), amount: 450_000) { _ in }
}
