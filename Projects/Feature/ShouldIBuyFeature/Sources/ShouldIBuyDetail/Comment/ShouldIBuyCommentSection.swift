import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyCommentSection

/// 상세 화면의 댓글 영역. 댓글 개수와 댓글 목록이다.
struct ShouldIBuyCommentSection: View {

    /// 댓글 영역의 상태와 액션.
    let viewModel: ShouldIBuyCommentsViewModel

    /// 내 댓글의 더보기를 눌렀을 때 할 일. 누른 댓글의 식별자를 넘긴다.
    let onMore: (ShouldIBuyComment.ID) -> Void

    /// 뷰 본문.
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: .s4) {
                Text("댓글")
                Text(self.viewModel.commentCount, format: .number)
                    .foregroundStyle(Color.brand600)
            }
            .typography(.body3, weight: .semibold)
            .foregroundStyle(.textIconPrimaryBk)
            .padding(.top, .s20)
            .padding(.bottom, .s8)
            ForEach(self.viewModel.rows) { row in
                ShouldIBuyCommentRowView(row: row) {
                    self.onMore(row.id)
                }
            }
        }
        .padding(.horizontal, .s16)
        .padding(.bottom, .s24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .task {
            await self.viewModel.loadIfNeeded()
        }
    }
}

// MARK: - ShouldIBuyCommentInput

/// 상세 화면 아래에 고정되는 댓글 입력창. 붙이는 위치와 커서 상태는 상세 화면이 정한다.
struct ShouldIBuyCommentInput: View {

    /// 댓글 영역의 상태와 액션.
    let viewModel: ShouldIBuyCommentsViewModel

    /// 입력칸에 커서가 있는지.
    var isFocused: FocusState<Bool>.Binding

    /// 뷰 본문.
    var body: some View {
        ShouldIBuyCommentInputBar(
            text: Bindable(self.viewModel).commentText,
            visibility: self.viewModel.commentVisibility,
            canSend: self.viewModel.canSendComment,
            isFocused: self.isFocused,
            onToggleVisibility: self.viewModel.toggleCommentVisibility,
            onSend: {
                Task {
                    await self.viewModel.sendComment()
                }
            }
        )
    }
}
