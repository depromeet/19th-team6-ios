import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - GroupHomeScopeTabs

/// Figma `filter_tabs`. 그룹 글과 내 고민을 고르는 탭. 글이 있으면 이름 옆에 개수를 붙인다.
struct GroupHomeScopeTabs: View {

    /// 지금 고른 탭.
    let selection: ShouldIBuyScope

    /// 탭마다의 글 개수. 받아 오기 전이면 값이 없다.
    let counts: [ShouldIBuyScope: Int]

    /// 탭을 눌렀을 때 할 일.
    let onSelect: (ShouldIBuyScope) -> Void

    /// 뷰 본문.
    var body: some View {
        HStack(spacing: .s4) {
            ForEach(ShouldIBuyScope.allCases, id: \.self) { scope in
                self.chip(scope)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, .s16)
        .padding(.vertical, .s8)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(.borderSubtleLight)
                .frame(height: Layout.borderWidth)
        }
    }

    /// 탭 하나. 고르면 검은 바탕에 흰 글자다.
    private func chip(_ scope: ShouldIBuyScope) -> some View {
        let isSelected = scope == self.selection

        return Button {
            self.onSelect(scope)
        } label: {
            Text(self.title(scope))
                .typography(.caption1, weight: isSelected ? .semibold : .medium)
                .foregroundStyle(isSelected ? .textIconPrimaryWt : .textIconSecondary)
                .lineLimit(1)
                .padding(.horizontal, .s12)
                .padding(.vertical, .s8)
                .background(isSelected ? .bgBk : .bgWt, in: .capsule)
                .overlay {
                    Capsule()
                        .strokeBorder(isSelected ? .borderSubtleLight : .bgTertiary, lineWidth: Layout.borderWidth)
                }
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// 탭 이름. 글이 없거나 받아 오기 전이면 개수를 뺀다. 예: 글 3개 → `그룹 3`, 글 없음 → `그룹`
    private func title(_ scope: ShouldIBuyScope) -> String {
        let name = switch scope {
        case .group: "그룹"
        case .mine: "내 고민"
        }
        guard let count = self.counts[scope], count > 0 else { return name }

        return "\(name) \(count.formatted())"
    }
}

// MARK: - Layout

/// 그룹 / 내 고민 탭의 Figma 값.
private enum Layout {

    static let borderWidth: CGFloat = 1
}

#Preview {
    @Previewable @State var selection = ShouldIBuyScope.group

    GroupHomeScopeTabs(selection: selection, counts: [.group: 3, .mine: 0]) { selection = $0 }
}
