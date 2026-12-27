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

    /// 댓글 목록.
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

    /// 댓글을 처음 불러오는 동안 보이는 스피너.
    private var loadingView: some View {
        // TODO: 로딩 디자인이 정해지면 바꾼다.
        ProgressView()
            .accessibilityLabel("로딩 중")
            .frame(maxWidth: .infinity)
            .padding(.vertical, .s32)
    }

    /// 댓글을 불러오지 못했을 때 보이는 문구와 새로고침 버튼.
    private var failureView: some View {
        // TODO: 실패 디자인이 정해지면 바꾼다.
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

/// 상세 화면 아래에 고정되는 댓글 입력창.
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
