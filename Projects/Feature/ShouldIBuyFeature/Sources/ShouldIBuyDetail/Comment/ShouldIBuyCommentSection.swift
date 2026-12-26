import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyCommentSection

/// 상세 화면의 댓글 영역. 댓글 수와 댓글 목록이다. 댓글 수는 받은 목록에서 세고, 목록이 없으면 숨긴다.
struct ShouldIBuyCommentSection: View {

    /// 댓글 영역의 상태와 액션.
    let viewModel: ShouldIBuyCommentsViewModel

    /// 댓글이 달린 글의 투표 종류. 댓글의 투표 배지를 사/사지마로 그릴지 A/B로 그릴지 정한다.
    let voteKind: Vote.Kind

    /// 내 댓글의 더보기를 눌렀을 때 할 일. 누른 댓글의 식별자를 넘긴다.
    let onMore: (ShouldIBuyComment.ID) -> Void

    /// 뷰 본문.
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: .s4) {
                Text("댓글")
                // TODO: 답글을 다루기 시작하면 답글도 함께 센다.
                if let comments = self.viewModel.loadState.value {
                    Text(comments.count, format: .number)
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

    /// 댓글 목록. 목록의 상태에 따라 바뀐다.
    @ViewBuilder
    private var list: some View {
        switch self.viewModel.loadState {
        case .loading:
            self.loadingView
        case let .loaded(comments):
            ForEach(self.viewModel.rows(for: comments, kind: self.voteKind)) { row in
                ShouldIBuyCommentRowView(row: row) {
                    self.onMore(row.id)
                }
            }
        case .failed:
            self.failureView
        }
    }

    /// 보여 줄 댓글 없이 불러오는 동안 댓글 자리에 도는 스피너.
    private var loadingView: some View {
        // TODO: 확정되지 않은 디자인이다. 로딩 화면이 정해지면 바꾼다.
        ProgressView()
            .accessibilityLabel("로딩 중")
            .frame(maxWidth: .infinity)
            .padding(.vertical, .s32)
    }

    /// 댓글을 받지 못했을 때 댓글 자리에 보이는 문구와 새로고침 버튼.
    private var failureView: some View {
        // TODO: 확정되지 않은 디자인이다. 실패 화면이 정해지면 바꾼다.
        VStack(spacing: .s16) {
            Text("로딩 실패")
            Button("새로고침") {
                Task { await self.viewModel.reload() }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, .s32)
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
