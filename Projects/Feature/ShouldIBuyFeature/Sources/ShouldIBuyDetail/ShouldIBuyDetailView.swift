import SwiftUI

import DesignSystem
import FeatureUtils
import ShouldIBuyDomain

// MARK: - ShouldIBuyDetailView

/// 살까말까 글 하나의 상세 화면.
public struct ShouldIBuyDetailView: View {

    /// 화면의 상태와 액션. 밖에서 만들어 넣어 준다.
    private let viewModel: ShouldIBuyDetailViewModel

    /// 댓글 입력칸에 커서가 있는지. 글 영역을 누르면 내린다.
    @FocusState private var isCommentFocused: Bool

    /// 토스트를 띄우는 함수.
    @Environment(\.showToast) private var showToast

    /// ViewModel을 받아 화면을 만든다.
    public init(viewModel: ShouldIBuyDetailViewModel) {
        self.viewModel = viewModel
    }

    /// 뷰 본문.
    public var body: some View {
        Group {
            switch self.viewModel.post.loadState {
            case .loading:
                self.loadingView
            case let .loaded(summary):
                self.content(summary)
            case .failed:
                self.failureView
            }
        }
        .background(Color.bgWt)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            self.toolbarContent
        }
        .toolbar(.hidden, for: .tabBar)
        .sheet(isPresented: self.isPresentingMenu) {
            self.menu
        }
        .sheet(isPresented: self.isPresentingCloseVoteSheet) {
            self.closeVoteSheet
        }
        .dsAlert(
            isPresented: self.isPresentingDeletePostAlert,
            title: "살까말까를 삭제할까요?",
            message: "공유된 방에서 모두 삭제돼요",
            confirmTitle: "삭제하기",
            confirmVariant: .danger
        ) {
            Task { await self.perform { try await self.viewModel.confirmDeletePost() } }
        }
        .dsAlert(
            isPresented: self.isPresentingDeleteCommentAlert,
            title: "댓글을 삭제할까요?",
            message: "삭제한 댓글은 되돌릴 수 없어요",
            confirmTitle: "삭제하기",
            confirmVariant: .danger
        ) {
            Task { await self.perform { try await self.viewModel.confirmDeleteComment() } }
        }
        .task {
            await self.perform { try await self.viewModel.loadIfNeeded() }
        }
        .refreshable {
            await self.perform { try await self.viewModel.reload() }
        }
    }

    // MARK: 로딩과 실패

    /// 글을 처음 불러오는 동안 보이는 회색 글 자리. 댓글 영역은 글을 받은 뒤에 보인다.
    private var loadingView: some View {
        // TODO: 확정되지 않은 디자인이다. 로딩 화면이 정해지면 바꾼다.
        ScrollView {
            ShouldIBuyPostSection(viewModel: self.viewModel.post, summary: .placeholder)
                .skeleton()
        }
        .scrollDisabled(true)
    }

    /// 글을 받지 못했을 때 화면 한가운데에 보이는 안내. 다시 시도해도 댓글은 다시 받지 않는다.
    private var failureView: some View {
        LoadFailureView { await self.perform { try await self.viewModel.post.reload() } }
            .frame(maxHeight: .infinity)
            .ignoresSafeArea()
    }

    // MARK: 툴바

    /// 뒤로가기 버튼과 제목, 오른쪽의 더보기 버튼.
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            self.navigationLeading
        }
        .dsGlassHidden()
        ToolbarItem(placement: .topBarTrailing) {
            self.moreButton
        }
        .dsGlassHidden()
    }

    /// 더보기 버튼. 내 글이고 투표가 끝나기 전일 때만 보인다.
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
        HStack(spacing: .s8) {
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

    /// 글이나 댓글의 더보기 메뉴 시트.
    @ViewBuilder
    private var menu: some View {
        if case let .menu(items) = self.viewModel.destination {
            ShouldIBuyMenu(
                items: items,
                onSelect: self.viewModel.selectMenuItem,
                onDismiss: self.viewModel.closeDestination
            )
            .dsFittedSheet(showsDragIndicator: true)
        }
    }

    /// 투표 마감 시트.
    @ViewBuilder
    private var closeVoteSheet: some View {
        if case let .closeVoteSheet(kind) = self.viewModel.destination {
            ShouldIBuyCloseVoteSheet(
                kind: kind,
                onConfirm: { decision in
                    Task { await self.perform { try await self.viewModel.confirmCloseVote(decision) } }
                },
                onDismiss: self.viewModel.closeDestination
            )
            .dsFittedSheet()
        }
    }

    // MARK: 글과 댓글

    /// 글과 댓글, 아래에 고정된 댓글 입력창.
    private func content(_ summary: ShouldIBuySummary) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ShouldIBuyPostSection(viewModel: self.viewModel.post, summary: summary)
                Color.bgSecondary
                    .frame(height: Layout.sectionDividerHeight)
                ShouldIBuyCommentSection(
                    viewModel: self.viewModel.comments,
                    voteKind: summary.shouldIBuy.vote.kind,
                    onMore: self.viewModel.showCommentMenu
                )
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
}

// MARK: - 실패 알림

extension ShouldIBuyDetailView {

    /// 동작을 하고, 실패하면 토스트로 알린다.
    private func perform(_ action: () async throws -> Void) async {
        do {
            try await action()
        } catch {
            self.showToast("잠시 후 다시 시도해주세요", kind: .failure)
        }
    }
}

// MARK: - 시트와 알럿 바인딩

extension ShouldIBuyDetailView {

    /// 더보기 메뉴를 띄웠는지.
    private var isPresentingMenu: Binding<Bool> {
        self.binding { if case .menu = $0 { true } else { false } }
    }

    /// 마감 시트를 띄웠는지.
    private var isPresentingCloseVoteSheet: Binding<Bool> {
        self.binding { if case .closeVoteSheet = $0 { true } else { false } }
    }

    /// 글 삭제 알럿을 띄웠는지. 취소하면 알럿만 닫힌다.
    private var isPresentingDeletePostAlert: Binding<Bool> {
        self.binding { $0 == .deletePostAlert }
    }

    /// 댓글 삭제 알럿을 띄웠는지. 취소하면 알럿만 닫힌다.
    private var isPresentingDeleteCommentAlert: Binding<Bool> {
        self.binding { if case .deleteCommentAlert = $0 { true } else { false } }
    }

    /// 지금 띄운 화면이 `matches`에 맞는지에 묶은 값. 사용자가 끌어내리거나 취소해 닫으면 ViewModel에 알린다.
    private func binding(
        _ matches: @escaping (ShouldIBuyDetailViewModel.Destination?) -> Bool
    ) -> Binding<Bool> {
        Binding(
            get: { matches(self.viewModel.destination) },
            set: { isPresented in
                if !isPresented, matches(self.viewModel.destination) {
                    self.viewModel.closeDestination()
                }
            }
        )
    }
}

// MARK: - Layout

/// 살까말까 상세 화면에서 쓰는 수치.
private enum Layout {

    static let sectionDividerHeight: CGFloat = 8
}
