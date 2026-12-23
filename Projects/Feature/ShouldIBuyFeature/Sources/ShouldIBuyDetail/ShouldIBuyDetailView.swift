import SwiftUI

import DesignSystem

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
        .sheet(isPresented: self.isPresenting(.menu), onDismiss: self.viewModel.manage.showPendingPresentation) {
            self.manageMenu
        }
        .dsAlert(
            isPresented: self.isPresenting(.deleteConfirmation),
            title: "살까말까를 삭제할까요?",
            message: "공유된 방 \(self.viewModel.post.sharedGroupCount)곳에서 모두 삭제돼요",
            confirmTitle: "삭제하기",
            confirmVariant: .danger
        ) {
            Task { await self.viewModel.manage.delete() }
        }
        .sheet(isPresented: self.isPresenting(.decision)) {
            self.decisionSheet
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
        if let summary = self.viewModel.post.summary,
           self.viewModel.manage.canManage(summary, now: Date()) {
            IconButton(.more, accessibilityLabel: "더보기") {
                self.viewModel.manage.showMenu()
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

    // MARK: 내 글 관리

    /// 띄운 화면이 `presentation`인지에 묶은 값. 사용자가 끌어내려 닫으면 ViewModel에 닫기를 알린다.
    private func isPresenting(_ presentation: ShouldIBuyManageViewModel.Presentation) -> Binding<Bool> {
        Binding(
            get: { self.viewModel.manage.presentation == presentation },
            set: { isPresented in
                if !isPresented, self.viewModel.manage.presentation == presentation {
                    self.viewModel.manage.dismiss()
                }
            }
        )
    }

    /// 더보기 메뉴 시트.
    private var manageMenu: some View {
        ShouldIBuyManageMenu(
            onCloseVote: self.viewModel.manage.showDecision,
            onDelete: self.viewModel.manage.askDelete,
            onDismiss: self.viewModel.manage.dismiss
        )
        .dsFittedSheet(showsDragIndicator: true)
    }

    /// 결정을 고르며 마감하는 시트.
    @ViewBuilder
    private var decisionSheet: some View {
        if let kind = self.viewModel.post.summary?.shouldIBuy.vote.kind {
            ShouldIBuyDecisionSheet(
                options: self.viewModel.manage.decisionOptions(for: kind),
                selectedOutcome: self.viewModel.manage.selectedOutcome,
                canCloseVote: self.viewModel.manage.canCloseVote,
                message: Bindable(self.viewModel.manage).decisionMessage,
                onSelect: self.viewModel.manage.selectOutcome,
                onCloseVote: {
                    Task { await self.viewModel.manage.closeVoteWithDecision() }
                },
                onDismiss: self.viewModel.manage.dismiss
            )
            .dsFittedSheet()
        }
    }
}

// MARK: - ShouldIBuyDetailView.Constants

/// 살까말까 상세 화면에서 쓰는 수치.
private extension ShouldIBuyDetailView {

    enum Constants {

        static let sectionDividerHeight: CGFloat = 8
    }
}
