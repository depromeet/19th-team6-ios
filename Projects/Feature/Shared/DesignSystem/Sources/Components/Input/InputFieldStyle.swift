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
    ///   - isInvalid: 입력한 값에 오류가 있는지. 오류가 있으면 입력 중이어도 테두리가 빨강이다.
    ///   - emphasizesFocus: 입력 중일 때 테두리를 굵게 할지. 끄면 색만 바뀐다.
    ///   - onTap: 칸을 눌렀을 때 할 일. 여백을 눌러도 입력할 수 있게 키보드를 올린다.
    ///   - onClear: 지우기 버튼을 눌렀을 때 할 일.
    func inputFieldStyle(
        isFocused: Bool,
        showsClearButton: Bool,
        isInvalid: Bool = false,
        emphasizesFocus: Bool = true,
        onTap: @escaping () -> Void,
        onClear: @escaping () -> Void
    ) -> some View {
        self.modifier(
            InputFieldStyle(
                isFocused: isFocused,
                showsClearButton: showsClearButton,
                isInvalid: isInvalid,
                emphasizesFocus: emphasizesFocus,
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

    /// 입력한 값에 오류가 있는지.
    let isInvalid: Bool

    /// 입력 중일 때 테두리를 굵게 할지.
    let emphasizesFocus: Bool

    /// 칸을 눌렀을 때 할 일.
    let onTap: () -> Void

    /// 지우기 버튼을 눌렀을 때 할 일.
    let onClear: () -> Void

    func body(content: Content) -> some View {
        HStack(spacing: 0) {
            // 지우기 버튼 옆 글자를 눌렀을 때 버튼이 눌리지 않게, 탭은 버튼을 뺀 나머지가 직접 받는다.
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .padding(.leading, .s16)
                .padding(.trailing, self.showsClearButton ? .s8 : .s16)
                .contentShape(.rect)
                .onTapGesture(perform: self.onTap)

            if self.showsClearButton {
                self.clearButton
                    .padding(.trailing, .s16)
            }
        }
        .tint(.brand500)
        .frame(height: Layout.height)
        .background(.bgWt, in: RoundedRectangle(cornerRadius: .r8))
        .overlay {
            RoundedRectangle(cornerRadius: .r8)
                .strokeBorder(
                    self.borderColor,
                    lineWidth: self.isFocused && self.emphasizesFocus ? Layout.focusedBorderWidth : Layout.borderWidth
                )
        }
    }

    /// 테두리 색. 오류를 입력 중 표시보다 먼저 보인다.
    private var borderColor: Color {
        if self.isInvalid { return .textIconDanger }
        return self.isFocused ? .brand500 : .borderDefault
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

/// 입력칸의 Figma 값. 지우기 버튼의 눌리는 영역은 옆 글자와 겹치지 않게 아이콘 20에서 사방으로 8씩만 넓힌다.
private enum Layout {

    static let height: CGFloat = 56
    static let borderWidth: CGFloat = 1
    static let focusedBorderWidth: CGFloat = 1.5
    static let clearTouchOutset: CGFloat = 8
}
