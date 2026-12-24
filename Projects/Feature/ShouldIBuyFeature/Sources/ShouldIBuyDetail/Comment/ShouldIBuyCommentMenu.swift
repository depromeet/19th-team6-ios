import SwiftUI

import DesignSystem

// MARK: - ShouldIBuyCommentMenu

/// 내 댓글의 더보기 메뉴. 댓글 삭제하기와 닫기 버튼을 보인다.
struct ShouldIBuyCommentMenu: View {

    /// 댓글 삭제하기를 눌렀을 때 할 일.
    let onDelete: () -> Void

    /// 닫기를 눌렀을 때 할 일.
    let onDismiss: () -> Void

    /// 뷰 본문.
    var body: some View {
        VStack(spacing: .s24) {
            ShouldIBuyMenuRow(title: "댓글 삭제하기", symbol: .icon(.trash), action: self.onDelete)
            Button("닫기", action: self.onDismiss)
                .buttonStyle(.ds(.outlined))
                .padding(.horizontal, .s16)
        }
        .padding(.top, .s24)
        .padding(.bottom, .s8)
    }
}

#Preview {
    ShouldIBuyCommentMenu(onDelete: {}, onDismiss: {})
}
