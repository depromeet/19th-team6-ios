import SwiftUI

import DesignSystem
import FeatureUtils

// MARK: - GoalSettingSheet

/// 이달 목표 금액을 바꾸는 바텀시트. 아래에 하루 목표 계산식을 바로 보여 준다.
struct GoalSettingSheet: View {

    /// 이번 달(1~12).
    let month: Int

    /// 이번 달 일수.
    let numberOfDays: Int

    /// "변경하기"를 누르면 새 이달 목표를 넘긴다.
    let onChange: (Int) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var amount: Int

    @FocusState private var isFocused: Bool

    private static let maximumAmount = 99_999_999

    init(currentAmount: Int, month: Int, numberOfDays: Int, onChange: @escaping (Int) -> Void) {
        self._amount = State(initialValue: currentAmount)
        self.month = month
        self.numberOfDays = numberOfDays
        self.onChange = onChange
    }

    private var dailyGoal: Int {
        self.numberOfDays > 0 ? self.amount / self.numberOfDays : 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("목표 금액 설정")
                    .typography(.body3, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)

                Spacer()

                IconButton(.close, size: .small, accessibilityLabel: "닫기") {
                    self.dismiss()
                }
            }
            .padding(.bottom, .s20)

            Text("이달 목표")
                .typography(.caption1, weight: .medium)
                .foregroundStyle(.textIconSecondary)
                .padding(.bottom, .s8)

            self.amountField
                .padding(.bottom, .s16)

            self.formula
                .padding(.bottom, .s12)

            HStack(spacing: .s4) {
                IconView(.info, size: .s16)
                Text("변경하면 \(self.month)월 모든 날짜에 적용돼요")
                    .typography(.caption1, weight: .medium)
            }
            .foregroundStyle(.textIconSecondary)
            .padding(.bottom, .s24)

            Button("변경하기") {
                self.onChange(self.amount)
                self.dismiss()
            }
            .buttonStyle(.ds(.primary))
            .disabled(self.amount <= 0)
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s24)
        .padding(.bottom, .s8)
        .onAppear {
            self.isFocused = true
        }
    }

    private var amountField: some View {
        HStack(spacing: .s4) {
            ZStack(alignment: .leading) {
                TextField("", text: self.digits)
                    .keyboardType(.numberPad)
                    .focused(self.$isFocused)
                    .frame(width: 1)
                    .opacity(0.01)

                HStack(spacing: 0) {
                    Text(self.amount == 0 ? "0" : AmountFormat.number(self.amount))
                        .typography(.body2, weight: .semibold)
                        .foregroundStyle(self.amount == 0 ? .textIconTertiary : .textIconPrimaryBk)

                    if self.isFocused {
                        Rectangle()
                            .fill(Color.brand500)
                            .frame(width: 2, height: 22)
                    }
                }
            }

            Spacer()

            Text("원")
                .typography(.body2, weight: .medium)
                .foregroundStyle(.textIconSecondary)
        }
        .padding(.horizontal, .s16)
        .frame(height: 56)
        .background(
            RoundedRectangle(cornerRadius: .r12)
                .strokeBorder(self.isFocused ? Color.brand500 : Color.borderDefault, lineWidth: 1)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            self.isFocused = true
        }
    }

    private var formula: some View {
        HStack(spacing: 0) {
            self.formulaItem(title: "이달 목표", value: "\(AmountFormat.number(self.amount))원")
            self.formulaOperator("÷")
            self.formulaItem(title: "\(self.month)월", value: "\(self.numberOfDays)일")
            self.formulaOperator("=")
            self.formulaItem(title: "하루 목표", value: "\(AmountFormat.number(self.dailyGoal))원", isResult: true)
        }
        .padding(.vertical, .s16)
        .background(RoundedRectangle(cornerRadius: .r12).fill(Color.bgPrimary))
    }

    private func formulaItem(title: String, value: String, isResult: Bool = false) -> some View {
        VStack(spacing: .s4) {
            Text(title)
                .typography(.caption2, weight: .medium)
                .foregroundStyle(isResult ? Color.brand600 : Color.textIconTertiary)

            Text(value)
                .typography(.body3, weight: .semibold)
                .foregroundStyle(isResult ? Color.brand700 : Color.textIconPrimaryBk)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    private func formulaOperator(_ symbol: String) -> some View {
        Text(symbol)
            .typography(.body3, weight: .medium)
            .foregroundStyle(.textIconTertiary)
            .frame(width: 16)
    }

    private var digits: Binding<String> {
        Binding {
            self.amount == 0 ? "" : String(self.amount)
        } set: { text in
            let digits = String(text.filter(\.isNumber).prefix(8))
            self.amount = min(Int(digits) ?? 0, Self.maximumAmount)
        }
    }
}
