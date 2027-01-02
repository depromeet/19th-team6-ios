import SwiftUI

import FoundationExtension

// MARK: - InputTextField

/// Figma `input_field`. 글자를 받는 한 줄 입력칸. 따로 정하지 않으면 최대 글자 수를 넘긴 글자는 받지 않는다.
///
/// ```swift
/// InputTextField("이름을 입력해 주세요", text: $name, limit: 20)
/// ```
/// 넘겼을 때 안내를 보여 주려면 할 일을 함께 넘긴다.
///
/// ```swift
/// InputTextField("이름을 입력해 주세요", text: $name, limit: 10) { showsLimitMessage = true }
/// ```
/// 넘긴 글자도 그대로 두고 오류로 알리려면 `allowsExceeding`과 `isInvalid`를 함께 넘긴다.
///
/// ```swift
/// InputTextField("이름을 입력해 주세요", text: $name, limit: 10, isInvalid: name.count > 10, allowsExceeding: true)
/// ```
/// 키보드를 밖에서 올리거나 내려야 하면 `TextField`처럼 `.focused`를 붙인다.
public struct InputTextField: View {

    /// 비어 있을 때 보이는 안내 글자.
    private let placeholder: String

    /// 입력한 글자.
    @Binding private var text: String

    /// 최대 글자 수.
    private let limit: Int

    /// 오른쪽에 "5/20"처럼 글자 수를 보일지.
    private let showsCount: Bool

    /// 입력한 글자가 있을 때 지우기 버튼을 보일지.
    private let showsClearButton: Bool

    /// 입력한 값에 오류가 있는지. 오류가 있으면 테두리와 글자 수가 빨강이다.
    private let isInvalid: Bool

    /// 입력 중일 때 테두리를 굵게 할지.
    private let emphasizesFocus: Bool

    /// 최대 글자 수를 넘긴 글자도 받을지.
    private let allowsExceeding: Bool

    /// 최대 글자 수를 넘겨 입력했을 때 할 일. 할 일이 없으면 `nil`이다.
    private let onLimitExceeded: (() -> Void)?

    /// 키보드를 받았는지.
    @FocusState private var isFocused: Bool

    /// 안내 글자, 입력한 글자, 최대 글자 수로 입력칸을 만든다.
    /// - Parameters:
    ///   - showsCount: 글자 수를 보일지.
    ///   - showsClearButton: 입력한 글자가 있을 때 지우기 버튼을 보일지.
    ///   - isInvalid: 입력한 값에 오류가 있는지.
    ///   - emphasizesFocus: 입력 중일 때 테두리를 굵게 할지. 끄면 색만 바뀐다.
    ///   - allowsExceeding: 최대 글자 수를 넘긴 글자도 받을지. 받으면 `onLimitExceeded`는 부르지 않는다.
    ///   - onLimitExceeded: 최대 글자 수를 넘겨 입력할 때마다 할 일. 딱 맞게 채웠을 때는 부르지 않는다.
    public init(
        _ placeholder: String,
        text: Binding<String>,
        limit: Int,
        showsCount: Bool = true,
        showsClearButton: Bool = true,
        isInvalid: Bool = false,
        emphasizesFocus: Bool = true,
        allowsExceeding: Bool = false,
        onLimitExceeded: (() -> Void)? = nil
    ) {
        self.placeholder = placeholder
        self._text = text
        self.limit = limit
        self.showsCount = showsCount
        self.showsClearButton = showsClearButton
        self.isInvalid = isInvalid
        self.emphasizesFocus = emphasizesFocus
        self.allowsExceeding = allowsExceeding
        self.onLimitExceeded = onLimitExceeded
    }

    public var body: some View {
        HStack(spacing: .s8) {
            TextField(
                self.placeholder,
                text: self.$text,
                prompt: Text(self.placeholder).foregroundStyle(.textIconTertiary)
            )
            .typography(.body3, weight: .medium)
            .foregroundStyle(.textIconPrimaryBk)
            .focused(self.$isFocused)

            if self.showsCount {
                Text("\(self.text.count)/\(self.limit)")
                    .typography(.caption2, weight: .medium)
                    .foregroundStyle(self.isInvalid ? Color.textIconDanger : Color.textIconTertiary)
                    .fixedSize()
            }
        }
        .inputFieldStyle(
            isFocused: self.isFocused,
            showsClearButton: self.showsClearButton && !self.text.isEmpty,
            isInvalid: self.isInvalid,
            emphasizesFocus: self.emphasizesFocus
        ) {
            self.isFocused = true
        } onClear: {
            self.text = ""
        }
        .onChange(of: self.text) { previous, text in
            guard !self.allowsExceeding else {
                return
            }

            let limited = TextInputLimit.apply(text, previous: previous, limit: self.limit)
            if limited != text {
                self.text = limited
                self.onLimitExceeded?()
            }
        }
    }
}

#Preview {
    @Previewable @State var name = ""

    VStack(spacing: .s16) {
        InputTextField("이름을 입력해 주세요", text: $name, limit: 20)
        InputTextField("이름을 입력해 주세요", text: $name, limit: 20, showsCount: false)
        InputTextField("이름을 입력해 주세요", text: $name, limit: 5, isInvalid: name.count > 5, allowsExceeding: true)
    }
    .padding(.s16)
}
