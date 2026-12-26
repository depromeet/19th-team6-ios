import Combine
import Foundation
import Observation

import FeatureUtils
import ShouldIBuyDomain

// MARK: - ShouldIBuyDetailViewModel

/// 살까말까 상세 화면 전체를 대표한다. 살까말까 구독, 화면 전환(`destination`), 화면 닫기, 불러오기 순서를 맡는다.
@MainActor
@Observable
public final class ShouldIBuyDetailViewModel {

    /// 화면의 상태. 글이 정한다. 글 영역과 댓글 영역은 글을 받은 뒤에만 있다.
    private(set) var loadState: LoadState<Content> = .loading

    /// 지금 띄운 시트나 알럿. 아무것도 띄우지 않았으면 `nil`이다.
    private(set) var destination: Destination?

    /// 화면을 닫는 동작.
    @ObservationIgnored public var onClose: (() -> Void)?

    /// 처음 불러오기를 시작했는지. 같은 조회를 다시 보내지 않으려고 둔다.
    @ObservationIgnored private var didStartLoading = false

    /// 살까말까 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 보여 줄 살까말까의 식별자.
    private let id: ShouldIBuy.ID

    /// 살까말까 하나를 구독하는 UseCase.
    private let observeSummary: any ObserveSummaryUseCase

    /// 살까말까 하나를 받아 오는 UseCase.
    private let loadSummary: any LoadSummaryUseCase

    /// 처음 받은 살까말까로 글 영역과 댓글 영역의 ViewModel을 만드는 클로저.
    private let makeContent: @MainActor (ShouldIBuySummary) -> Content

    /// 식별자와 UseCase를 받아 만들고, 살까말까 구독을 시작한다.
    public init(
        id: ShouldIBuy.ID,
        observeSummary: any ObserveSummaryUseCase,
        loadSummary: any LoadSummaryUseCase,
        vote: any VoteUseCase,
        fetchComments: any FetchCommentsUseCase,
        postComment: any PostCommentUseCase,
        deleteComment: any DeleteCommentUseCase,
        closeVote: any CloseVoteUseCase,
        deleteShouldIBuy: any DeleteShouldIBuyUseCase
    ) {
        self.id = id
        self.observeSummary = observeSummary
        self.loadSummary = loadSummary
        self.makeContent = { summary in
            Content(
                post: ShouldIBuyPostViewModel(
                    summary: summary,
                    vote: vote,
                    closeVote: closeVote,
                    deleteShouldIBuy: deleteShouldIBuy
                ),
                comments: ShouldIBuyCommentsViewModel(
                    summary: summary,
                    fetchComments: fetchComments,
                    postComment: postComment,
                    deleteComment: deleteComment
                )
            )
        }
        self.bind()
    }

    /// 살까말까 구독을 시작한다.
    private func bind() {
        self.observeSummary.execute(id: self.id)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] summary in
                self?.receive(summary)
            }
            .store(in: &self.cancellables)
    }

    /// 받은 살까말까를 화면에 반영한다. 처음이면 두 영역의 ViewModel을 만들고, 그 뒤로는 값만 바꾼다.
    /// 다시 만들면 쓰던 댓글과 보던 상품이 사라진다.
    private func receive(_ summary: ShouldIBuySummary) {
        if let content = self.loadState.value {
            content.post.update(summary)
            content.comments.update(summary)
        } else {
            self.loadState.receive(self.makeContent(summary))
        }
    }
}

// MARK: - ShouldIBuyDetailViewModel.Content

extension ShouldIBuyDetailViewModel {

    /// 글을 받은 뒤에 보여 줄 두 영역의 ViewModel.
    struct Content {

        /// 글 영역(글쓴이, 상품, 투표)의 ViewModel.
        let post: ShouldIBuyPostViewModel

        /// 댓글 영역(목록, 입력창)의 ViewModel.
        let comments: ShouldIBuyCommentsViewModel
    }
}

// MARK: - 불러오기

extension ShouldIBuyDetailViewModel {

    /// 처음이거나 에러 상태일 때만 글을 불러온다. 댓글은 댓글 영역이 화면에 나타날 때 스스로 불러온다.
    func loadIfNeeded() async {
        guard !self.didStartLoading || self.loadState.isFailed else { return }

        self.didStartLoading = true
        await self.reloadSummary()
    }

    /// 글과 댓글을 함께 다시 불러온다. 서로 기다리지 않아서 먼저 도착한 쪽이 먼저 보인다.
    func reload() async {
        async let summaryReload: Void = self.reloadSummary()
        async let commentsReload: Void = self.reloadComments()
        _ = await (summaryReload, commentsReload)
    }

    /// 글을 다시 받아 오게 한다. 받는 중에 화면이 사라져도 취소하지 않는다.
    private func reloadSummary() async {
        self.loadState.startLoading()
        await Task {
            await self.fetchSummary()
        }.value
    }

    /// 댓글을 다시 받아 오게 한다. 글을 받기 전이면 댓글 영역이 없어서 아무것도 하지 않는다.
    private func reloadComments() async {
        await self.loadState.value?.comments.reload()
    }

    /// 글을 받아 온다. 받은 글은 구독으로 오므로, 여기서는 실패만 상태에 반영한다.
    private func fetchSummary() async {
        do {
            try await self.loadSummary.execute(id: self.id)
        } catch {
            self.loadState.fail()
        }
    }
}

// MARK: - 표시 값

extension ShouldIBuyDetailViewModel {

    /// 화면 위쪽 제목. 글을 받기 전에는 "살까말까"다.
    var screenTitle: String {
        self.loadState.value?.post.screenTitle ?? "살까말까"
    }

    /// 내 글 더보기 버튼을 보여 줄지. 글을 받기 전에는 `false`다.
    func canManagePost(now: Date) -> Bool {
        self.loadState.value?.post.canManage(now: now) ?? false
    }
}

// MARK: - 화면 전환

extension ShouldIBuyDetailViewModel {

    /// 화면을 닫는다.
    func close() {
        self.onClose?()
    }

    /// 내 글 더보기 메뉴를 띄운다.
    func showPostMenu() {
        self.destination = .postMenu
    }

    /// 글 삭제 알럿을 띄운다.
    func showDeletePostAlert() {
        self.destination = .deletePostAlert
    }

    /// 내 댓글 더보기 메뉴를 띄운다.
    func showCommentMenu(id commentID: ShouldIBuyComment.ID) {
        self.destination = .commentMenu(commentID)
    }

    /// 글 메뉴 대신 마감 시트를 띄운다.
    func showCloseVoteSheet() {
        guard let kind = self.loadState.value?.post.summary.shouldIBuy.vote.kind else { return }

        self.destination = .closeVoteSheet(kind)
    }

    /// 댓글 삭제 알럿을 띄운다.
    func showDeleteCommentAlert() {
        guard case let .commentMenu(commentID) = self.destination else { return }

        self.destination = .deleteCommentAlert(commentID)
    }

    /// 띄운 시트나 알럿을 닫는다.
    func closeDestination() {
        self.destination = nil
    }
}

// MARK: - 확정

extension ShouldIBuyDetailViewModel {

    /// 글 삭제를 확정한다. 알럿을 먼저 닫아 두 번 눌리지 않게 하고, 지운 뒤 화면을 닫는다.
    func confirmDeletePost() {
        self.closeDestination()
        guard let post = self.loadState.value?.post else { return }

        Task {
            do {
                try await post.delete()
                self.close()
            } catch {
                // TODO: 서버 도입 후 삭제 실패 처리하기. 지금은 실패를 가정하지 않아 상세 화면에 그대로 남는다.
            }
        }
    }

    /// 고른 결정으로 마감을 확정한다. 시트를 먼저 닫아 두 번 눌리지 않게 하고, 마감한 뒤 화면을 닫는다.
    func confirmCloseVote(_ decision: Vote.Decision) async {
        self.closeDestination()
        guard let post = self.loadState.value?.post else { return }

        do {
            try await post.closeVote(with: decision)
            self.close()
        } catch {
            // TODO: 서버 도입 후 마감 실패 처리하기. 지금은 실패를 가정하지 않아 상세 화면에 그대로 남는다.
        }
    }

    /// 댓글 삭제를 확정한다. 알럿을 닫고 댓글 ViewModel에 지우게 한다.
    func confirmDeleteComment() {
        guard case let .deleteCommentAlert(commentID) = self.destination else { return }

        self.closeDestination()
        guard let comments = self.loadState.value?.comments else { return }

        Task {
            await comments.delete(id: commentID)
        }
    }
}

// MARK: - ShouldIBuyDetailViewModel.Destination

extension ShouldIBuyDetailViewModel {

    /// 상세 화면에서 띄우는 시트와 알럿. 한 번에 하나만 뜬다.
    enum Destination: Equatable {

        /// 내 글 더보기 메뉴(투표 마감하기, 삭제하기, 닫기).
        case postMenu

        /// 글 삭제 알럿.
        case deletePostAlert

        /// 결정을 고르며 마감하는 시트. 투표 종류로 선택지를 만든다.
        case closeVoteSheet(Vote.Kind)

        /// 내 댓글 더보기 메뉴(댓글 삭제하기, 닫기).
        case commentMenu(ShouldIBuyComment.ID)

        /// 그 댓글의 삭제 알럿.
        case deleteCommentAlert(ShouldIBuyComment.ID)
    }
}
