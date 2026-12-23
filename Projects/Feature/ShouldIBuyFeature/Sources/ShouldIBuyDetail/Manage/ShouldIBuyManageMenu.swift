import SwiftUI

import DesignSystem

// MARK: - ShouldIBuyManageMenu

/// 내 글의 더보기 메뉴. 수정하기, 투표 마감하기, 삭제하기와 닫기 버튼을 보인다.
/// 수정하기는 모양만 있고 눌러도 아무 일도 없다.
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
                // TODO: 수정하기 기능이 정해지면 동작을 붙인다. 지금은 눌러도 아무 일도 없다.
                ShouldIBuyMenuRow(title: "수정하기", symbol: .icon(.edit)) {}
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
