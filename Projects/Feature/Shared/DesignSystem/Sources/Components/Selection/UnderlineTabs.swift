import SwiftUI

// MARK: - UnderlineTabs

/// Figma `underline_tab`. 화면 위쪽에서 내용을 바꾸는 탭 줄. 칸을 똑같이 나누고, 고른 칸 아래에 굵은 선을 긋는다.
///
/// ```swift
/// UnderlineTabs(selection: $type, options: [.expense, .income]) { $0.title }
/// ```
public struct UnderlineTabs<Value: Hashable & Sendable>: View {

    /// 고른 값.
    @Binding private var selection: Value

    /// 고를 수 있는 값. 화면에 이 순서대로 놓인다.
    private let options: [Value]

    /// 값마다 보여 줄 글자.
    private let title: (Value) -> String

    /// 고른 값, 고를 수 있는 값, 값마다 보여 줄 글자로 탭 줄을 만든다.
    public init(selection: Binding<Value>, options: [Value], title: @escaping (Value) -> String) {
        self._selection = selection
        self.options = options
        self.title = title
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(self.options, id: \.self) { option in
                self.tab(option)
            }
        }
        .padding(.horizontal, .s16)
        .background(alignment: .bottom) {
            Rectangle()
                .fill(.borderDefault)
                .frame(height: Layout.borderWidth)
        }
        .background(.bgWt)
    }

    /// 탭 한 칸. 고르면 글자와 밑줄이 검정이다.
    private func tab(_ option: Value) -> some View {
        let isSelected = option == self.selection

        return Button {
            self.selection = option
        } label: {
            Text(self.title(option))
                .typography(.body3, weight: .semibold)
                .foregroundStyle(isSelected ? .textIconPrimaryBk : .textIconSecondary)
                .lineLimit(1)
                .frame(maxWidth: .infinity)
                .padding(.vertical, .s12)
                .overlay(alignment: .bottom) {
                    if isSelected {
                        Rectangle()
                            .fill(.bgBk)
                            .frame(height: Layout.selectionWidth)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.dsPlain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Layout

/// 탭 줄의 Figma 값.
private enum Layout {

    static let borderWidth: CGFloat = 1
    static let selectionWidth: CGFloat = 2
}

#Preview {
    @Previewable @State var selection = "지출"

    UnderlineTabs(selection: $selection, options: ["지출", "수입"]) { $0 }
}
