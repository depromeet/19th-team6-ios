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
            switch self.viewModel.loadState {
            case .loading:
                self.loadingView
            case let .loaded(summary):
                self.loaded(summary)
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
            isPresented: self.isPresentingDeletePostAlert,
            title: "살까말까를 삭제할까요?",
            message: "공유된 방에서 모두 삭제돼요",
            confirmTitle: "삭제하기",
            confirmVariant: .danger
        ) {
            self.viewModel.confirmDeletePost()
        }
        .dsAlert(
            isPresented: self.isPresentingDeleteCommentAlert,
            title: "댓글을 삭제할까요?",
            message: "삭제한 댓글은 되돌릴 수 없어요",
            confirmTitle: "삭제하기",
            confirmVariant: .danger
        ) {
            self.viewModel.confirmDeleteComment()
        }
        .task {
            await self.viewModel.loadIfNeeded()
        }
        .refreshable {
            await self.viewModel.reload()
        }
    }

    // MARK: 불러오기 전

    /// 보여 줄 글 없이 불러오는 동안 화면 가운데에 도는 스피너.
    private var loadingView: some View {
        // TODO: 확정되지 않은 디자인이다. 로딩 화면이 정해지면 바꾼다.
        ProgressView()
            .accessibilityLabel("로딩 중")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// 글을 받지 못했을 때 화면 가운데에 보이는 문구와 새로고침 버튼.
    private var failureView: some View {
        // TODO: 확정되지 않은 디자인이다. 실패 화면이 정해지면 바꾼다.
        VStack(spacing: .s16) {
            Text("로딩 실패")
            Button("새로고침") {
                Task { await self.viewModel.post.reload() }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: 불러온 뒤

    /// 글과 댓글, 아래 고정된 댓글 입력창. 글이 로드됐을 때만 그려서, 댓글이 먼저 와도 글 없이 보이지 않는다.
    private func loaded(_ summary: ShouldIBuySummary) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ShouldIBuyPostSection(viewModel: self.viewModel.post, summary: summary)
                Color.bgSecondary
                    .frame(height: Constants.sectionDividerHeight)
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

    /// 더보기 버튼. 내 글이고 투표가 끝나기 전일 때만 보인다.
    @ViewBuilder
    private var moreButton: some View {
        if self.viewModel.canManagePost(now: Date()) {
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

    /// 내 글 더보기 메뉴 시트.
    private var postMenu: some View {
        ShouldIBuyPostMenu(
            onCloseVote: self.viewModel.showCloseVoteSheet,
            onDelete: self.viewModel.showDeletePostAlert,
            onDismiss: self.viewModel.closeDestination
        )
        .dsFittedSheet(showsDragIndicator: true)
    }

    /// 결정을 고르며 마감하는 시트.
    private func closeVoteSheet(_ kind: Vote.Kind) -> some View {
        ShouldIBuyCloseVoteSheet(
            kind: kind,
            onConfirm: { decision in
                Task { await self.viewModel.confirmCloseVote(decision) }
            },
            onDismiss: self.viewModel.closeDestination
        )
        .dsFittedSheet()
    }

    /// 내 댓글 더보기 메뉴 시트.
    private var commentMenu: some View {
        ShouldIBuyCommentMenu(
            onDelete: self.viewModel.showDeleteCommentAlert,
            onDismiss: self.viewModel.closeDestination
        )
        .dsFittedSheet(showsDragIndicator: true)
    }
}

// MARK: - 시트와 알럿 바인딩

// TODO: `Destination`의 case마다 바인딩을 따로 만들지 않게 리팩토링하기. case가 늘 때마다 비슷한 바인딩이 하나씩 늘어난다.
extension ShouldIBuyDetailView {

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

    /// 내 글 더보기 메뉴를 띄웠는지.
    private var isPresentingPostMenu: Binding<Bool> {
        self.binding { $0 == .postMenu }
    }

    /// 글 삭제 알럿을 띄웠는지. 취소하면 알럿만 닫힌다.
    private var isPresentingDeletePostAlert: Binding<Bool> {
        self.binding { $0 == .deletePostAlert }
    }

    /// 내 댓글 더보기 메뉴를 띄웠는지.
    private var isPresentingCommentMenu: Binding<Bool> {
        self.binding { if case .commentMenu = $0 { true } else { false } }
    }

    /// 댓글 삭제 알럿을 띄웠는지. 취소하면 알럿만 닫힌다.
    private var isPresentingDeleteCommentAlert: Binding<Bool> {
        self.binding { if case .deleteCommentAlert = $0 { true } else { false } }
    }

    /// 마감 시트에 묶은 값. 닫히는 동안에도 시트 내용이 남도록 `sheet(item:)`에 쓴다.
    private var closeVoteSheetItem: Binding<CloseVoteSheetItem?> {
        Binding(
            get: {
                guard case let .closeVoteSheet(kind) = self.viewModel.destination else { return nil }

                return CloseVoteSheetItem(kind: kind)
            },
            set: { item in
                if item == nil, case .closeVoteSheet = self.viewModel.destination {
                    self.viewModel.closeDestination()
                }
            }
        )
    }
}

// MARK: - CloseVoteSheetItem

/// 마감 시트를 `sheet(item:)`으로 띄우려고 투표 종류를 감싼 값.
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
