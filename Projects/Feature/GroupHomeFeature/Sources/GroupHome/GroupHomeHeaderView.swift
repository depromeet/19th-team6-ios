import SwiftUI

import DesignSystem

// MARK: - GroupHomeHeaderView

/// 그룹 홈 맨 위 줄. "살까말까 / 채팅" 글자 탭과 채팅방 추가, 알림 아이콘이 있다.
struct GroupHomeHeaderView: View {

    let onAddChat: () -> Void

    /// 토스트를 띄우는 함수.
    @Environment(\.showToast) private var showToast

    /// 뷰 본문.
    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: .s8) {
                Text("살까말까")
                    .foregroundStyle(.textIconPrimaryBk)
                    .accessibilityAddTraits(.isHeader)
                Text("채팅")
                    .foregroundStyle(.textIconTertiary)
            }
            .typography(.body1, weight: .semibold)
            Spacer(minLength: Space.s12.rawValue)
            Button(action: self.onAddChat) {
                self.icon(.chatPlusFill).contentShape(Rectangle())
            }
            .accessibilityLabel("채팅방 만들기 또는 들어가기")
            // TODO: 알림 화면이 생기면 연결한다.
            IconButton(.bellFill, touchSize: .small, accessibilityLabel: "알림") {
                self.showToast("준비 중인 기능이에요")
            }
            .frame(width: Layout.iconAreaSize, height: Layout.iconAreaSize)
        }
        .lineLimit(1)
        .padding(.horizontal, .s16)
        .frame(height: Layout.height)
    }

    /// 아이콘 하나와 그 자리.
    private func icon(_ icon: Icon) -> some View {
        IconView(icon, size: .s24)
            .foregroundStyle(.textIconPrimaryBk)
            .frame(width: Layout.iconAreaSize, height: Layout.iconAreaSize)
    }
}

// MARK: - Layout

/// 그룹 홈 맨 위 줄의 Figma 값.
private enum Layout {

    static let height: CGFloat = 54
    static let iconAreaSize: CGFloat = 40
}

#Preview {
    GroupHomeHeaderView {}
}
