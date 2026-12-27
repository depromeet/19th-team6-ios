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

    /// 댓글 목록. 로딩과 실패도 이 자리에서만 보이고, 댓글이 0개면 안내를 보여 준다.
    @ViewBuilder
    private var list: some View {
        switch self.viewModel.loadState {
        case .loading:
            self.loadingView
        case let .loaded(comments):
            if comments.isEmpty {
                self.emptyState
            } else {
                ForEach(self.viewModel.rows(for: comments, kind: self.voteKind)) { row in
                    ShouldIBuyCommentRowView(row: row) {
                        self.onMore(row.id)
                    }
                }
            }
        case .failed:
            self.failureView
        }
    }

    /// 댓글이 0개일 때 첫 댓글을 권하는 안내.
    private var emptyState: some View {
        VStack(spacing: .s16) {
            Image(character: .thinking)
                .resizable()
                .scaledToFit()
                .padding(Layout.characterInset)
                .frame(width: Layout.characterSize, height: Layout.characterSize)
                .accessibilityHidden(true)
            VStack(spacing: .s4) {
                Text("아직 댓글이 없어요")
                    .typography(.body2, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                Text("가장 먼저 의견을 남겨보세요")
                    .typography(.caption1, weight: .medium)
                    .foregroundStyle(.textIconSecondary)
            }
            .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Layout.emptyVerticalPadding)
    }

    /// 댓글을 처음 불러오는 동안 보이는 스피너.
    private var loadingView: some View {
        // TODO: 확정되지 않은 디자인이다. 로딩 화면이 정해지면 바꾼다.
        ProgressView()
            .accessibilityLabel("로딩 중")
            .frame(maxWidth: .infinity)
            .padding(.vertical, .s32)
    }

    /// 댓글을 불러오지 못했을 때 보이는 문구와 새로고침 버튼.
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

// MARK: - Layout

/// 댓글 0개 안내의 Figma 값. 위아래 여백은 Figma의 48에서 제목 아래 여백 8을 뺀 값이다.
private enum Layout {

    static let characterSize: CGFloat = 56
    static let characterInset: CGFloat = 3.27
    static let emptyVerticalPadding: CGFloat = 40
}
