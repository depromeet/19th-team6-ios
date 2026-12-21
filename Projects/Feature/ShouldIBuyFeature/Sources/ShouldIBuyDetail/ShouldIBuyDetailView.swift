import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyDetailView

/// 살까말까 글 하나의 상세 화면.
public struct ShouldIBuyDetailView: View {

    /// 화면의 상태와 액션. 밖에서 만들어 넣어 준다.
    private let viewModel: ShouldIBuyDetailViewModel

    /// 댓글 입력칸에 커서가 있는지. 글 영역을 누르면 내린다.
    @FocusState private var isCommentFocused: Bool

    /// ViewModel을 받아 화면을 만든다.
    public init(viewModel: ShouldIBuyDetailViewModel) {
        self.viewModel = viewModel
    }

    /// 뷰 본문.
    public var body: some View {
        Group {
            if self.viewModel.post.summary != nil {
                self.loaded
            } else {
                // TODO: 서버 도입 후 첫 불러오기 실패 화면과 다시 시도 붙이기. 지금은 실패하면 빈 화면으로 남는다. (viewState 필요)
                Color.clear
            }
        }
        .background(Color.bgWt)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            self.toolbarContent
        }
        .toolbar(.hidden, for: .tabBar)
        .sheet(isPresented: self.isPresentingPostMenu) {
            self.postMenu
        }
        .sheet(item: self.closeVoteSheetItem) { item in
            self.closeVoteSheet(item.kind)
        }
        .sheet(isPresented: self.isPresentingCommentMenu) {
            self.commentMenu
        }
        .dsAlert(
            isPresented: self.isAskingDelete,
            title: "살까말까를 삭제할까요?",
            message: "공유된 방 \(self.viewModel.post.sharedGroupCount)곳에서 모두 삭제돼요",
            confirmTitle: "삭제하기",
            confirmVariant: .danger
        ) {
            self.withoutSlide(self.viewModel.confirmDeletePost)
        }
        .dsAlert(
            isPresented: self.isAskingDeleteComment,
            title: "댓글을 삭제할까요?",
            message: "삭제한 댓글은 되돌릴 수 없어요",
            confirmTitle: "삭제하기",
            confirmVariant: .danger
        ) {
            self.withoutSlide(self.viewModel.confirmDeleteComment)
        }
        .task {
            await self.viewModel.loadIfNeeded()
        }
        .refreshable {
            await self.viewModel.reload()
        }
    }

    // MARK: 불러온 뒤

    /// 글과 댓글, 아래 고정된 댓글 입력창.
    private var loaded: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ShouldIBuyPostSection(viewModel: self.viewModel.post)
                Color.bgSecondary
                    .frame(height: Constants.sectionDividerHeight)
                ShouldIBuyCommentSection(viewModel: self.viewModel.comments)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .simultaneousGesture(TapGesture().onEnded {
            self.isCommentFocused = false
        })
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ShouldIBuyCommentInput(viewModel: self.viewModel.comments, isFocused: self.$isCommentFocused)
        }
    }

    // MARK: 툴바

    /// 뒤로가기 버튼과 그 옆의 화면 제목, 오른쪽의 더보기 버튼. iOS 26의 리퀴드 글라스 배경은 끈다.
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        if #available(iOS 26.0, *) {
            ToolbarItem(placement: .topBarLeading) {
                self.navigationLeading
            }
            .sharedBackgroundVisibility(.hidden)
            ToolbarItem(placement: .topBarTrailing) {
                self.moreButton
            }
            .sharedBackgroundVisibility(.hidden)
        } else {
            ToolbarItem(placement: .topBarLeading) {
                self.navigationLeading
            }
            ToolbarItem(placement: .topBarTrailing) {
                self.moreButton
            }
        }
    }

    /// 더보기 버튼. 내 글이고 마감 시각 전일 때만 보인다.
    @ViewBuilder
    private var moreButton: some View {
        if self.viewModel.post.canManage(now: Date()) {
            IconButton(.more, accessibilityLabel: "더보기") {
                self.viewModel.showPostMenu()
            }
        }
    }

    /// 뒤로가기 버튼과 그 옆의 화면 제목.
    private var navigationLeading: some View {
        HStack(spacing: 0) {
            IconButton(.chevronLeft, accessibilityLabel: "뒤로") {
                self.viewModel.close()
            }
            Text(self.viewModel.post.screenTitle)
                .typography(.body3, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
                .fixedSize()
        }
    }

    // MARK: 시트와 알럿

    /// 지금 띄운 화면이 `matches`에 맞는지에 묶은 값. 사용자가 끌어내리거나 취소해 닫으면 `onDismiss`를 부른다.
    private func binding(
        _ matches: @escaping (ShouldIBuyDetailViewModel.Destination?) -> Bool,
        onDismiss: @escaping () -> Void
    ) -> Binding<Bool> {
        Binding(
            get: { matches(self.viewModel.destination) },
            set: { isPresented in
                if !isPresented, matches(self.viewModel.destination) {
                    onDismiss()
                }
            }
        )
    }

    /// 내 글 더보기 메뉴를 띄웠는지. 삭제 알럿이 위에 떠 있어도 메뉴는 남는다.
    private var isPresentingPostMenu: Binding<Bool> {
        self.binding({ if case .postMenu = $0 { true } else { false } }, onDismiss: self.viewModel.dismiss)
    }

    /// 글 메뉴 위에 삭제 알럿을 띄웠는지. 취소하면 메뉴로 돌아간다.
    private var isAskingDelete: Binding<Bool> {
        self.binding({ $0 == .postMenu(isAskingDelete: true) }, onDismiss: self.viewModel.dismissDeleteAlert)
    }

    /// 내 댓글 더보기 메뉴를 띄웠는지. 삭제 알럿이 위에 떠 있어도 메뉴는 남는다.
    private var isPresentingCommentMenu: Binding<Bool> {
        self.binding({ if case .commentMenu = $0 { true } else { false } }, onDismiss: self.viewModel.dismiss)
    }

    /// 댓글 메뉴 위에 삭제 알럿을 띄웠는지. 취소하면 메뉴로 돌아간다.
    private var isAskingDeleteComment: Binding<Bool> {
        self.binding(
            { if case .commentMenu(_, true) = $0 { true } else { false } },
            onDismiss: self.viewModel.dismissDeleteAlert
        )
    }

    /// 결정 선택 시트에 묶은 값. 닫히는 동안에도 시트 내용이 남도록 `sheet(item:)`에 쓴다.
    private var closeVoteSheetItem: Binding<CloseVoteSheetItem?> {
        Binding(
            get: {
                guard case let .closeVoteSheet(kind) = self.viewModel.destination else { return nil }

                return CloseVoteSheetItem(kind: kind)
            },
            set: { item in
                if item == nil, case .closeVoteSheet = self.viewModel.destination {
                    self.viewModel.dismiss()
                }
            }
        )
    }

    /// 알럿에서 확정해 메뉴와 알럿을 함께 닫을 때 쓴다. 메뉴 시트와 흐린 배경이 아래로 미끄러지지 않고, 시스템 알럿처럼 제자리에서 사라진다.
    private func withoutSlide(_ action: () -> Void) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction, action)
    }

    /// 내 글 더보기 메뉴 시트.
    private var postMenu: some View {
        ShouldIBuyManageMenu(
            onCloseVote: self.viewModel.showCloseVoteSheet,
            onDelete: self.viewModel.askDeletePost,
            onDismiss: self.viewModel.dismiss
        )
        .dsFittedSheet(showsDragIndicator: true)
    }

    /// 결정을 고르며 마감하는 시트.
    private func closeVoteSheet(_ kind: Vote.Kind) -> some View {
        ShouldIBuyDecisionSheet(
            kind: kind,
            onConfirm: { decision in
                Task { await self.viewModel.confirmCloseVote(decision) }
            },
            onDismiss: self.viewModel.dismiss
        )
        .dsFittedSheet()
    }

    /// 내 댓글 더보기 메뉴 시트.
    private var commentMenu: some View {
        ShouldIBuyCommentMenu(
            onDelete: self.viewModel.askDeleteComment,
            onDismiss: self.viewModel.dismiss
        )
        .dsFittedSheet(showsDragIndicator: true)
    }
}

// MARK: - CloseVoteSheetItem

/// 결정 선택 시트를 `sheet(item:)`으로 띄우려고 투표 종류를 감싼 값.
private struct CloseVoteSheetItem: Identifiable {

    /// 선택지를 만들 투표 종류.
    let kind: Vote.Kind

    /// 시트는 한 번에 하나라 늘 같은 값이다.
    var id: String { "closeVoteSheet" }
}

// MARK: - ShouldIBuyDetailView.Constants

/// 살까말까 상세 화면에서 쓰는 수치.
private extension ShouldIBuyDetailView {

    enum Constants {

        static let sectionDividerHeight: CGFloat = 8
    }
}
