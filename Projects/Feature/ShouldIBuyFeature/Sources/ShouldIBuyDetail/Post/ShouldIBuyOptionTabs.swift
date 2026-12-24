import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyOptionTabs

/// A/B 상품을 고르는 밑줄 탭. 칸 너비는 똑같이 나누고, 고른 칸 아래에 굵은 선을 긋는다.
/// DS에 없는 컴포넌트라 Feature에 직접 만든다.
struct ShouldIBuyOptionTabs: View {

    /// A/B 상품에 붙이는 글자. 상품 순서대로 `A`, `B`다.
    static let letters = ["A", "B"]

    /// 상품이 몇 번째인지(0부터)에 맞는 글자. 글자가 모자라면 빈 글자다.
    static func letter(at index: Int) -> String {
        self.letters.indices.contains(index) ? self.letters[index] : ""
    }

    /// 탭 하나에 보여 줄 값.
    struct Option: Identifiable {

        /// 상품 ID.
        let id: Vote.Product.ID

        /// 탭 글자.
        let title: String
    }

    /// 고른 상품 ID.
    @Binding var selection: Vote.Product.ID

    /// 탭 목록. 화면에 이 순서대로 놓인다.
    let options: [Option]

    /// 뷰 본문.
    var body: some View {
        HStack(spacing: 0) {
            ForEach(self.options) { option in
                self.tab(option)
            }
        }
        .overlay(alignment: .bottom) {
            Color.borderSubtleLight
                .frame(height: Constants.dividerHeight)
        }
    }

    /// 탭 하나.
    private func tab(_ option: Option) -> some View {
        let isSelected = option.id == self.selection
        return Button {
            self.selection = option.id
        } label: {
            Text(option.title)
                .typography(.caption1, weight: .semibold)
                .foregroundStyle(isSelected ? Color.textIconPrimaryBk : Color.textIconTertiary)
                .frame(maxWidth: .infinity)
                .frame(height: Constants.height)
                .overlay(alignment: .bottom) {
                    Color.textIconPrimaryBk
                        .frame(height: Constants.underlineHeight)
                        .opacity(isSelected ? 1 : 0)
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Constants

/// A/B 탭의 Figma 값.
private enum Constants {

    static let height: CGFloat = 48
    static let underlineHeight: CGFloat = 2
    static let dividerHeight: CGFloat = 1
}

#Preview {
    @Previewable @State var selection: Vote.Product.ID = 0
    ShouldIBuyOptionTabs(
        selection: $selection,
        options: [.init(id: 0, title: "A"), .init(id: 1, title: "B")]
    )
}
