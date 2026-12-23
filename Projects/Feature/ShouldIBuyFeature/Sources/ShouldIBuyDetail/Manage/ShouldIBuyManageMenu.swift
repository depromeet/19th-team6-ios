import SwiftUI

import DesignSystem

// MARK: - ShouldIBuyManageMenu

/// 내 글의 더보기 메뉴. 투표 마감하기, 삭제하기와 닫기 버튼을 보인다.
struct ShouldIBuyManageMenu: View {

    /// 투표 마감하기를 눌렀을 때 할 일.
    let onCloseVote: () -> Void

    /// 삭제하기를 눌렀을 때 할 일.
    let onDelete: () -> Void

    /// 닫기를 눌렀을 때 할 일.
    let onDismiss: () -> Void

    /// 뷰 본문.
    var body: some View {
        VStack(spacing: .s24) {
            VStack(spacing: 0) {
                ShouldIBuyMenuRow(title: "투표 마감하기", symbol: .clock, action: self.onCloseVote)
                ShouldIBuyMenuRow(title: "삭제하기", symbol: .icon(.trash), action: self.onDelete)
            }
            Button("닫기", action: self.onDismiss)
                .buttonStyle(.ds(.outlined))
                .padding(.horizontal, .s16)
        }
        .padding(.top, .s24)
        .padding(.bottom, .s8)
    }
}

#Preview {
    ShouldIBuyManageMenu(onCloseVote: {}, onDelete: {}, onDismiss: {})
}
