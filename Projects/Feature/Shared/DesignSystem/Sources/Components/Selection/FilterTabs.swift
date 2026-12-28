import SwiftUI

// MARK: - FilterTabs

/// Figma `filter_tabs`. 화면 위쪽에서 목록을 거르는 칩 줄. 칩이 넘치면 가로로 넘기고, 오른쪽에 남은 칩이 있으면 끝을 흐리게 가린다.
///
/// ```swift
/// FilterTabs(selection: $filter, options: Filter.allCases) { $0.title }
/// ```
public struct FilterTabs<Value: Hashable & Sendable>: View {

    /// 고른 값.
    @Binding private var selection: Value

    /// 고를 수 있는 값. 화면에 이 순서대로 놓인다.
    private let options: [Value]

    /// 값마다 보여 줄 글자.
    private let title: (Value) -> String

    /// 오른쪽에 아직 보이지 않는 칩이 있는지.
    @State private var hasHiddenTrailing = false

    /// 고른 값, 고를 수 있는 값, 값마다 보여 줄 글자로 칩 줄을 만든다.
    public init(selection: Binding<Value>, options: [Value], title: @escaping (Value) -> String) {
        self._selection = selection
        self.options = options
        self.title = title
    }

    public var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: .s4) {
                ForEach(self.options, id: \.self) { option in
                    self.chip(option)
                }
            }
            .padding(.horizontal, .s16)
            .padding(.vertical, .s8)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .onScrollGeometryChange(for: Bool.self) { geometry in
            // 소수점 오차로 끝에서도 남은 것처럼 보이지 않게 1pt를 봐준다.
            geometry.visibleRect.maxX < geometry.contentSize.width - 1
        } action: { _, hasHiddenTrailing in
            self.hasHiddenTrailing = hasHiddenTrailing
        }
        .overlay(alignment: .trailing) {
            if self.hasHiddenTrailing {
                LinearGradient(colors: [.bgWt.opacity(0), .bgWt], startPoint: .leading, endPoint: .trailing)
                    .frame(width: Constant.fadeWidth)
                    .allowsHitTesting(false)
            }
        }
        .background(.bgWt)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(.borderSubtleLight)
                .frame(height: Constant.borderWidth)
        }
    }

    /// 칩 하나. 고르면 검은 바탕에 흰 글자다.
    private func chip(_ option: Value) -> some View {
        let isSelected = option == self.selection

        return Button {
            self.selection = option
        } label: {
            Text(self.title(option))
                .typography(.caption1, weight: isSelected ? .semibold : .medium)
                .foregroundStyle(isSelected ? .textIconPrimaryWt : .textIconSecondary)
                .lineLimit(1)
                .padding(.horizontal, .s12)
                .padding(.vertical, .s8)
                .background(isSelected ? .bgBk : .bgWt, in: .capsule)
                .overlay {
                    Capsule()
                        .strokeBorder(isSelected ? .borderSubtleLight : .bgTertiary, lineWidth: Constant.borderWidth)
                }
                .contentShape(.capsule)
        }
        .buttonStyle(.dsPlain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Constant

/// 칩 줄의 Figma 값.
private enum Constant {

    static let borderWidth: CGFloat = 1
    static let fadeWidth: CGFloat = 24
}

#Preview {
    @Previewable @State var few = "전체"
    @Previewable @State var many = "전체"

    VStack(spacing: .s16) {
        FilterTabs(selection: $few, options: ["전체", "옵션 1"]) { $0 }
        FilterTabs(selection: $many, options: ["전체"] + (1 ... 8).map { "옵션 \($0)" }) { $0 }
    }
}
