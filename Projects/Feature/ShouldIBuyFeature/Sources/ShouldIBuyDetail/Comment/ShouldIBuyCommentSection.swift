import SwiftUI

import DesignSystem

// MARK: - ShouldIBuyCommentSection

/// 상세 화면의 댓글 영역. 댓글 개수와 댓글 목록이다.
struct ShouldIBuyCommentSection: View {

    /// 댓글 영역의 상태와 액션.
    let viewModel: ShouldIBuyCommentsViewModel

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
                    self.viewModel.showMenu(for: row.id)
                }
            }
        }
        .padding(.horizontal, .s16)
        .padding(.bottom, .s24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .sheet(isPresented: self.isPresentingMenu, onDismiss: self.viewModel.showPendingPresentation) {
            self.menu
        }
        .dsAlert(
            isPresented: self.isPresentingDeleteConfirmation,
            title: "댓글을 삭제할까요?",
            message: "삭제한 댓글은 되돌릴 수 없어요",
            confirmTitle: "삭제하기",
            confirmVariant: .danger
        ) {
            Task { await self.viewModel.delete() }
        }
    }
}

// MARK: - 내 댓글 관리

private extension ShouldIBuyCommentSection {

    /// 내 댓글의 더보기 메뉴를 띄웠는지에 묶은 값. 사용자가 끌어내려 닫으면 ViewModel에 닫기를 알린다.
    var isPresentingMenu: Binding<Bool> {
        Binding(
            get: {
                if case .menu = self.viewModel.presentation { true } else { false }
            },
            set: { isPresented in
                if !isPresented, case .menu = self.viewModel.presentation {
                    self.viewModel.dismiss()
                }
            }
        )
    }

    /// 댓글 삭제 확인 팝업을 띄웠는지에 묶은 값.
    var isPresentingDeleteConfirmation: Binding<Bool> {
        Binding(
            get: {
                if case .deleteConfirmation = self.viewModel.presentation { true } else { false }
            },
            set: { isPresented in
                if !isPresented, case .deleteConfirmation = self.viewModel.presentation {
                    self.viewModel.dismiss()
                }
            }
        )
    }

    /// 내 댓글의 더보기 메뉴 시트.
    var menu: some View {
        ShouldIBuyCommentMenu(
            onDelete: self.viewModel.askDelete,
            onDismiss: self.viewModel.dismiss
        )
        .dsFittedSheet(showsDragIndicator: true)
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
