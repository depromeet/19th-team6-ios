import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyCommentSection

/// 상세 화면의 댓글 영역. 댓글 수와 댓글 목록을 보여 준다.
struct ShouldIBuyCommentSection: View {

    /// 댓글 영역의 상태와 액션.
    let viewModel: ShouldIBuyCommentsViewModel

    /// 글의 투표 종류. 투표 배지의 모양을 정한다.
    let voteKind: Vote.Kind

    /// 내 댓글의 더보기를 눌렀을 때 할 일.
    let onMore: (ShouldIBuyComment.ID) -> Void

    /// 뷰 본문.
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: .s4) {
                Text("댓글")
                if let commentCount = self.viewModel.commentCount {
                    Text(commentCount, format: .number)
                        .foregroundStyle(Color.brand600)
                }
            }
            .typography(.body3, weight: .semibold)
            .foregroundStyle(.textIconPrimaryBk)
            .padding(.top, .s20)
            .padding(.bottom, .s8)
            self.list
        }
        .padding(.horizontal, .s16)
        .padding(.bottom, .s24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 댓글 목록. 불러오기 전이면 비어 있다.
    @ViewBuilder
    private var list: some View {
        // TODO: 화면 상태와 에러 처리 PR에서 로딩과 실패 화면을 넣는다.
        if let comments = self.viewModel.comments {
            ForEach(self.viewModel.rows(for: comments, kind: self.voteKind)) { row in
                ShouldIBuyCommentRowView(row: row) {
                    self.onMore(row.id)
                }
            }
        }
    }
}

// MARK: - ShouldIBuyCommentInput

/// 상세 화면 아래에 고정되는 댓글 입력창.
struct ShouldIBuyCommentInput: View {

    /// 댓글 영역의 상태와 액션.
    let viewModel: ShouldIBuyCommentsViewModel

    /// 입력칸에 커서가 있는지.
    var isFocused: FocusState<Bool>.Binding

    /// 입력칸에 보이는 글자. 입력할 때마다 받아들인 댓글로 다시 쓴다.
    @State private var text = ""

    /// 뷰 본문.
    var body: some View {
        ShouldIBuyCommentInputBar(
            text: self.$text,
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
        .onChange(of: self.text) { _, text in
            self.viewModel.updateCommentText(text)
            self.text = self.viewModel.commentText
        }
        // 댓글을 보내 ViewModel이 글을 비우면 입력칸도 비운다.
        .onChange(of: self.viewModel.commentText) { _, commentText in
            self.text = commentText
        }
    }
}
