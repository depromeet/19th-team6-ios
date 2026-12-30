import SwiftUI

import DesignSystem

// MARK: - ShouldIBuyMenu

/// 글과 댓글의 더보기 메뉴.
struct ShouldIBuyMenu: View {

    /// 보여 줄 항목. 위에서부터 이 순서로 놓인다.
    let items: [ShouldIBuyMenuItem]

    /// 항목을 눌렀을 때 할 일.
    let onSelect: (ShouldIBuyMenuItem) -> Void

    /// 닫기를 눌렀을 때 할 일.
    let onDismiss: () -> Void

    /// 뷰 본문.
    var body: some View {
        VStack(spacing: .s16) {
            VStack(spacing: 0) {
                ForEach(self.items, id: \.self) { item in
                    self.row(item)
                }
            }
            Button("닫기", action: self.onDismiss)
                .buttonStyle(.ds(.outlined))
                .padding(.horizontal, .s16)
        }
        .padding(.top, .s24)
        .padding(.bottom, .s8)
    }

    /// 항목 한 줄.
    private func row(_ item: ShouldIBuyMenuItem) -> some View {
        switch item {
        case .closeVote:
            ShouldIBuyMenuRow(title: "투표 마감하기", symbol: .clock) { self.onSelect(item) }
        case .deletePost:
            ShouldIBuyMenuRow(title: "삭제하기", symbol: .icon(.trash)) { self.onSelect(item) }
        case .deleteComment:
            ShouldIBuyMenuRow(title: "댓글 삭제하기", symbol: .icon(.trash)) { self.onSelect(item) }
        }
    }
}

#Preview {
    ShouldIBuyMenu(items: [.closeVote, .deletePost], onSelect: { _ in }, onDismiss: {})
}
