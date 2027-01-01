import SwiftUI

// MARK: - InputFieldStyle

public extension View {

    /// Figma `input_field`의 테두리와 지우기 버튼을 두른다.
    /// 글자를 받는 칸은 `InputTextField`를 쓰고, 금액처럼 입력을 따로 처리하는 칸에만 직접 붙인다.
    ///
    /// ```swift
    /// TextField("0", text: $amount)
    ///     .keyboardType(.numberPad)
    ///     .focused($isFocused)
    ///     .inputFieldStyle(isFocused: isFocused, showsClearButton: !amount.isEmpty) {
    ///         isFocused = true
    ///     } onClear: {
    ///         amount = ""
    ///     }
    /// ```
    /// - Parameters:
    ///   - isFocused: 입력 중인지. 입력 중이면 테두리가 초록이다.
    ///   - showsClearButton: 지우기 버튼을 보일지. 보통 지울 값이 있을 때만 보인다.
    ///   - onTap: 칸을 눌렀을 때 할 일. 여백을 눌러도 입력할 수 있게 키보드를 올린다.
    ///   - onClear: 지우기 버튼을 눌렀을 때 할 일.
    func inputFieldStyle(
        isFocused: Bool,
        showsClearButton: Bool,
        onTap: @escaping () -> Void,
        onClear: @escaping () -> Void
    ) -> some View {
        self.modifier(
            InputFieldStyle(
                isFocused: isFocused,
                showsClearButton: showsClearButton,
                onTap: onTap,
                onClear: onClear
            )
        )
    }
}

// MARK: - InputFieldStyle

/// 입력칸의 테두리와 지우기 버튼.
private struct InputFieldStyle: ViewModifier {

    /// 입력 중인지.
    let isFocused: Bool

    /// 지우기 버튼을 보일지.
    let showsClearButton: Bool

    /// 칸을 눌렀을 때 할 일.
    let onTap: () -> Void

    /// 지우기 버튼을 눌렀을 때 할 일.
    let onClear: () -> Void

    func body(content: Content) -> some View {
        HStack(spacing: .s8) {
            content
                .frame(maxWidth: .infinity, alignment: .leading)

            if self.showsClearButton {
                self.clearButton
            }
        }
        .tint(.brand500)
        .padding(.horizontal, .s16)
        .frame(height: Layout.height)
        .background(.bgWt, in: RoundedRectangle(cornerRadius: .r8))
        .overlay {
            RoundedRectangle(cornerRadius: .r8)
                .strokeBorder(
                    self.isFocused ? Color.brand500 : Color.borderDefault,
                    lineWidth: self.isFocused ? Layout.focusedBorderWidth : Layout.borderWidth
                )
        }
        .contentShape(RoundedRectangle(cornerRadius: .r8))
        .onTapGesture(perform: self.onTap)
    }

    /// 값을 한 번에 지우는 버튼. 자리는 아이콘 크기이고, 눌리는 영역만 더 넓다.
    private var clearButton: some View {
        Button(action: self.onClear) {
            IconView(.closeCircleFill, size: .s20)
                .foregroundStyle(.textIconTertiary)
                .contentShape(Circle().inset(by: -Layout.clearTouchOutset))
        }
        .buttonStyle(.dsPlain)
        .accessibilityLabel("입력한 내용 지우기")
    }
}

// MARK: - Layout

/// 입력칸의 Figma 값. 지우기 버튼의 눌리는 영역은 아이콘 20에서 사방으로 12씩 넓힌 44다.
private enum Layout {

    static let height: CGFloat = 56
    static let borderWidth: CGFloat = 1
    static let focusedBorderWidth: CGFloat = 1.5
    static let clearTouchOutset: CGFloat = 12
}
