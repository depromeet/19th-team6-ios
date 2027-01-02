import SwiftUI

import DesignSystem

// MARK: - ItemSectionHeader

/// 내 카테고리와 내 즐겨찾기 목록에서 묶음 위에 붙는 제목.
struct ItemSectionHeader: View {

    /// 묶음 이름. 예: "추가한 카테고리".
    let title: String

    /// 오른쪽 끝에 보일 개수. 예: "8/14". 보일 개수가 없으면 `nil`이다.
    var count: String?

    var body: some View {
        HStack {
            Text(self.title)
                .typography(.caption1, weight: .semibold)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)

            if let count = self.count {
                Text(count)
                    .typography(.caption1, weight: .medium)
            }
        }
        .foregroundStyle(.textIconTertiary)
        .padding(.vertical, .s12)
    }
}
