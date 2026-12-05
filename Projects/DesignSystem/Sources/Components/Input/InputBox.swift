import SwiftUI

// MARK: - InputBoxContainer

/// Figma `input_box`의 공통 틀. 흰 바탕, 1pt 테두리, 모서리 12, 안쪽 여백 16.
struct InputBoxContainer<Content: View>: View {

    /// 눌려 있는지. 눌리면 안쪽이 `bgPrimary`가 된다.
    let isPressed: Bool

    /// 안에 놓을 내용.
    @ViewBuilder let content: () -> Content

    var body: some View {
        HStack(spacing: Space.s8) {
            self.content()
        }
        .padding(Space.s16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: Radius.r12)
                .fill(.bgWt)
                .overlay {
                    // 테두리 안쪽에 들어가도록 모서리를 1pt 줄인다.
                    RoundedRectangle(cornerRadius: Radius.r12 - 1)
                        .fill(.bgPrimary)
                        .padding(1)
                        .opacity(self.isPressed ? 1 : 0)
                        .dsPressAnimation(isPressed: self.isPressed)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.r12)
                        .strokeBorder(.borderDefault, lineWidth: 1)
                }
        }
        .contentShape(RoundedRectangle(cornerRadius: Radius.r12))
    }
}

// MARK: - InputBoxButtonStyle

/// 누르면 화면을 여는 입력칸(카테고리·날짜)의 눌림 모양.
struct InputBoxButtonStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {
        InputBoxContainer(isPressed: configuration.isPressed) {
            configuration.label
        }
    }
}

// MARK: - InputBox

/// Figma `input_box` text. 글자를 직접 입력하는 칸.
///
/// ```swift
/// InputBox(text: $memo, placeholder: "메모를 입력해 주세요")
/// ```
public struct InputBox: View {

    /// 입력한 글자.
    @Binding private var text: String

    /// 비어 있을 때 보여 줄 안내 글자.
    private let placeholder: String

    /// 글자 입력칸을 만든다.
    public init(text: Binding<String>, placeholder: String) {
        self._text = text
        self.placeholder = placeholder
    }

    public var body: some View {
        InputBoxContainer(isPressed: false) {
            TextField(text: self.$text) {
                Text(self.placeholder)
                    .foregroundStyle(.textIconTertiary)
            }
            .typography(.body3, weight: .medium)
            .foregroundStyle(.textIconPrimaryBk)
            .tint(.brand500)
        }
    }
}

// MARK: - ValueInputBox

/// Figma `input_box` value. 금액을 입력하는 칸. 숫자 뒤에 "원"이 붙는다.
///
/// ```swift
/// ValueInputBox(value: $amount, placeholder: "금액")
/// ```
public struct ValueInputBox: View {

    /// 입력한 금액. 비어 있으면 `nil`.
    @Binding private var value: Int?

    /// 비어 있을 때 보여 줄 안내 글자.
    private let placeholder: String

    /// 금액 입력칸을 만든다.
    public init(value: Binding<Int?>, placeholder: String) {
        self._value = value
        self.placeholder = placeholder
    }

    public var body: some View {
        InputBoxContainer(isPressed: false) {
            HStack(spacing: Space.s4) {
                TextField(value: self.$value, format: .number) {
                    Text(self.placeholder)
                        .foregroundStyle(.textIconTertiary)
                }
                .keyboardType(.numberPad)
                .fixedSize()
                .typography(.body3, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
                .tint(.brand500)
                // 금액 단위. Figma처럼 숫자보다 가는 글꼴, 보조 색으로 그린다.
                Text("원")
                    .typography(.body3, weight: .medium)
                    .foregroundStyle(.textIconSecondary)
            }
            Spacer(minLength: 0)
        }
    }
}

// MARK: - CategoryInputBox

/// Figma `input_box` category. 누르면 카테고리 선택 화면을 연다.
///
/// ```swift
/// CategoryInputBox(icon: .food, title: "식비") { isPickerPresented = true }
/// ```
public struct CategoryInputBox: View {

    /// 고른 카테고리 아이콘. 고르기 전이면 `nil`.
    private let icon: CategoryIcon?

    /// 보여 줄 글자. 고르기 전이면 안내 글자를 넘긴다.
    private let title: String

    /// 눌렀을 때 할 일.
    private let action: () -> Void

    /// 카테고리 입력칸을 만든다.
    public init(icon: CategoryIcon?, title: String, action: @escaping () -> Void) {
        self.icon = icon
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: self.action) {
            if let icon {
                IconView(icon, size: .s24)
            }
            Text(self.title)
                .typography(.body3, weight: .medium)
                .foregroundStyle(icon == nil ? Color.textIconTertiary : Color.textIconPrimaryBk)
                .lineLimit(1)
            Spacer(minLength: 0)
            IconView(.chevronRight, size: .s20)
                .foregroundStyle(.textIconTertiary)
        }
        .buttonStyle(InputBoxButtonStyle())
    }
}

// MARK: - DateInputBox

/// Figma `input_box` date. 누르면 날짜 선택 화면을 연다. 날짜는 "11월 20일 (금)" 꼴로 보인다.
///
/// ```swift
/// DateInputBox(date: date) { isDatePickerPresented = true }
/// ```
public struct DateInputBox: View {

    /// 보여 줄 날짜.
    private let date: Date

    /// 눌렀을 때 할 일.
    private let action: () -> Void

    /// 날짜 입력칸을 만든다.
    public init(date: Date, action: @escaping () -> Void) {
        self.date = date
        self.action = action
    }

    public var body: some View {
        Button(action: self.action) {
            Text(self.date, format: .dateTime.month().day().weekday(.abbreviated))
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)
                .lineLimit(1)
            Spacer(minLength: 0)
            IconView(.calendar, size: .s20)
                .foregroundStyle(.textIconTertiary)
        }
        .buttonStyle(InputBoxButtonStyle())
    }
}

#Preview {
    @Previewable @State var text = ""
    @Previewable @State var amount: Int? = 12000
    VStack(spacing: Space.s12) {
        InputBox(text: $text, placeholder: "내용을 입력해 주세요")
        ValueInputBox(value: $amount, placeholder: "0")
        CategoryInputBox(icon: .food, title: "식비") {}
        CategoryInputBox(icon: nil, title: "카테고리를 골라 주세요") {}
        DateInputBox(date: .now) {}
    }
    .padding(Space.s20)
    .background(.bgPrimary)
}
