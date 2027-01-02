import SwiftUI

import DesignSystem

// MARK: - AmountTextField

/// 금액을 입력받는 칸. 숫자와 쉼표만 받고, 받아들인 금액을 쉼표 넣은 숫자로 다시 쓴다.
/// 쓰는 쪽이 금액을 바꿔도 칸에 그대로 보인다. 최대 금액을 넘으면 이전 금액을 둔다.
/// 글꼴, 색, 키보드 포커스는 쓰는 쪽이 붙인다.
///
/// ```swift
/// AmountTextField(amount: $amount, maximumAmount: 99_999_999) {
///     showToast("최대 99,999,999원까지 입력할 수 있어요")
/// }
/// ```
public struct AmountTextField: View {

    /// 받아들인 금액(원). 칸을 비우면 0이다.
    @Binding private var amount: Int

    /// 비어 있을 때 보이는 안내 글자.
    private let prompt: Text

    /// 받을 수 있는 가장 큰 금액(원).
    private let maximumAmount: Int

    /// 최대 금액을 넘겨 입력했을 때 할 일.
    private let onLimitExceeded: () -> Void

    /// 칸에 보이는 글자.
    @State private var text: String

    /// 지금 `amount`를 채운 칸을 만든다.
    /// - Parameters:
    ///   - prompt: 비어 있을 때 보일 안내 글자. 정하지 않으면 `0`이다.
    ///   - onLimitExceeded: 최대 금액을 넘겨 입력할 때마다 할 일. 딱 맞게 채웠을 때는 부르지 않는다.
    public init(
        amount: Binding<Int>,
        prompt: Text = Text("0"),
        maximumAmount: Int,
        onLimitExceeded: @escaping () -> Void
    ) {
        self._amount = amount
        self.prompt = prompt
        self.maximumAmount = maximumAmount
        self.onLimitExceeded = onLimitExceeded
        self._text = State(initialValue: Self.text(for: amount.wrappedValue))
    }

    public var body: some View {
        TextField("금액", text: self.$text, prompt: self.prompt)
            .keyboardType(.numberPad)
            .onChange(of: self.text) { _, text in
                self.updateAmount(text: text)
                self.text = Self.text(for: self.amount)
            }
            .onChange(of: self.amount) { _, amount in
                self.text = Self.text(for: amount)
            }
    }

    /// 입력한 글자로 금액을 바꾼다. 받지 않은 입력은 이전 금액을 둔다.
    /// 예: `"4,500"` → `4500` / `""` → `0` / `"1.5"` → 받지 않음 / 최대 금액을 넘은 값 → 받지 않고 알림
    private func updateAmount(text: String) {
        let digits = text.filter { $0 != "," }
        guard digits.allSatisfy({ $0.isASCII && $0.isWholeNumber }) else {
            return
        }

        // 자릿수가 많아 Int로 바꿀 수 없는 값도 최대 금액을 넘은 것으로 본다.
        let amount = digits.isEmpty ? 0 : Int(digits)
        guard let amount, amount <= self.maximumAmount else {
            self.onLimitExceeded()
            return
        }

        self.amount = amount
    }

    /// 칸에 보일 글자. 0이면 비워서 안내 글자가 보이게 한다.
    private static func text(for amount: Int) -> String {
        amount == 0 ? "" : AmountFormat.number(amount)
    }
}

#Preview {
    @Previewable @State var amount = 4500

    AmountTextField(amount: $amount, maximumAmount: 99_999_999) {}
        .padding(.s16)
}
