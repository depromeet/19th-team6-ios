import SwiftUI

import DesignSystem

// MARK: - ItemSectionHeader

/// 내 카테고리와 내 즐겨찾기 목록에서 묶음 위에 붙는 제목.
struct ItemSectionHeader: View {

    /// 묶음 이름. 예: "추가한 카테고리".
    let title: String

    var body: some View {
        Text(self.title)
            .typography(.caption1, weight: .semibold)
            .foregroundStyle(.textIconTertiary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, .s12)
            .accessibilityAddTraits(.isHeader)
    }
}
