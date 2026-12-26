import Foundation
import Observation

import FeatureUtils
import ShouldIBuyDomain

// MARK: - ShouldIBuyDetailViewModel

/// 살까말까 상세 화면 전체를 대표한다. 화면 전체의 상태, 화면 전환(`destination`), 화면 닫기를 맡고, 불러오기는 글과 댓글의 ViewModel에 시킨다.
@MainActor
@Observable
public final class ShouldIBuyDetailViewModel {

    /// 글 영역(글쓴이, 상품, 투표)의 ViewModel.
    let post: ShouldIBuyPostViewModel

    /// 댓글 영역(목록, 입력창)의 ViewModel.
    let comments: ShouldIBuyCommentsViewModel

    /// 지금 띄운 시트나 알럿. 아무것도 띄우지 않았으면 `nil`이다.
    private(set) var destination: Destination?

    /// 화면을 닫는 동작.
    @ObservationIgnored public var onClose: (() -> Void)?

    /// 첫 조회를 시작했는지. 홈에서 받은 글로 먼저 로드됨이 돼도 첫 조회는 보내야 해서 상태와 따로 둔다.
    @ObservationIgnored private var didStartLoading = false

    /// 식별자와 UseCase를 받아 글과 댓글의 ViewModel을 만든다. 조회는 `loadIfNeeded()`가 시작한다.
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
        self.post = ShouldIBuyPostViewModel(
            id: id,
            observeSummary: observeSummary,
            loadSummary: loadSummary,
            vote: vote,
            closeVote: closeVote,
            deleteShouldIBuy: deleteShouldIBuy
        )
        self.comments = ShouldIBuyCommentsViewModel(
            shouldIBuyID: id,
            fetchComments: fetchComments,
            postComment: postComment,
            deleteComment: deleteComment
        )
    }
}

// MARK: - 화면 상태

extension ShouldIBuyDetailViewModel {

    /// 화면 전체의 상태. 글의 상태를 그대로 따른다. 댓글의 로딩 중과 에러는 댓글 영역 안에서만 보인다.
    var loadState: LoadState<ShouldIBuySummary> {
        self.post.loadState
    }

    /// 내 글 더보기 버튼을 보여 줄지. 화면이 로드됨이 아니면 `false`다.
    func canManagePost(now: Date) -> Bool {
        self.loadState.value != nil && self.post.canManage(now: now)
    }
}

// MARK: - 불러오기

extension ShouldIBuyDetailViewModel {

    /// 화면이 처음 나타날 때 글과 댓글을 불러온다. 다시 나타나면 아무것도 하지 않는다.
    func loadIfNeeded() async {
        guard !self.didStartLoading else { return }

        self.didStartLoading = true
        await self.reload()
    }

    /// 글과 댓글을 모두 불러온다. 당겨서 새로고침할 때도 부른다. 서로 기다리지 않고, 한쪽이 실패해도 다른 쪽은 그대로 진행한다.
    func reload() async {
        async let post: Void = self.post.reload()
        async let comments: Void = self.comments.reload()
        _ = await (post, comments)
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
        guard let kind = self.post.loadState.value?.shouldIBuy.vote.kind else { return }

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

        Task {
            do {
                try await self.post.delete()
                self.close()
            } catch {
                // TODO: 실패 안내 디자인이 정해지면 삭제 실패를 토스트로 알린다. 지금은 실패를 버리고 상세 화면에 그대로 남는다.
            }
        }
    }

    /// 고른 결정으로 마감을 확정한다. 시트를 먼저 닫아 두 번 눌리지 않게 하고, 마감한 뒤 화면을 닫는다.
    func confirmCloseVote(_ decision: Vote.Decision) async {
        self.closeDestination()

        do {
            try await self.post.closeVote(with: decision)
            self.close()
        } catch {
            // TODO: 실패 안내 디자인이 정해지면 마감 실패를 토스트로 알린다. 지금은 실패를 버리고 상세 화면에 그대로 남는다.
        }
    }

    /// 댓글 삭제를 확정한다. 알럿을 닫고 댓글 ViewModel에 지우게 한다.
    func confirmDeleteComment() {
        guard case let .deleteCommentAlert(commentID) = self.destination else { return }

        self.closeDestination()

        Task {
            await self.comments.delete(id: commentID)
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
