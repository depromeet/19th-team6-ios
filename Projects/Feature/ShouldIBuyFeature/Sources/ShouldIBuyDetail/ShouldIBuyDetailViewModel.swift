import Foundation
import Observation

import FeatureUtils
import ShouldIBuyDomain

// MARK: - ShouldIBuyDetailViewModel

/// 살까말까 상세 화면 전체의 ViewModel. 글과 댓글의 ViewModel을 만들어 갖고, 시트와 알럿, 화면 닫기를 맡는다.
@MainActor
@Observable
public final class ShouldIBuyDetailViewModel {

    /// 글 영역의 ViewModel.
    let post: ShouldIBuyPostViewModel

    /// 댓글 영역의 ViewModel.
    let comments: ShouldIBuyCommentsViewModel

    /// 지금 띄운 시트나 알럿. 아무것도 띄우지 않았으면 `nil`이다.
    private(set) var destination: Destination?

    /// 마지막으로 띄운 에러 토스트. 새 값이 들어올 때마다 화면이 토스트를 띄운다.
    private(set) var failureToast: FailureToast?

    /// 화면을 닫는 동작. 화면을 띄운 쪽이 넣는다.
    @ObservationIgnored public var onClose: (() -> Void)?

    /// 첫 조회를 시작했는지.
    @ObservationIgnored private var didStartLoading = false

    /// 식별자와 UseCase를 받아 글과 댓글의 ViewModel을 만든다.
    public init(
        id: ShouldIBuy.ID,
        observeSummaryUseCase: any ObserveSummaryUseCase,
        loadSummaryUseCase: any LoadSummaryUseCase,
        voteUseCase: any VoteUseCase,
        fetchCommentsUseCase: any FetchCommentsUseCase,
        postCommentUseCase: any PostCommentUseCase,
        deleteCommentUseCase: any DeleteCommentUseCase,
        closeVoteUseCase: any CloseVoteUseCase,
        deleteShouldIBuyUseCase: any DeleteShouldIBuyUseCase
    ) {
        self.post = ShouldIBuyPostViewModel(
            id: id,
            observeSummaryUseCase: observeSummaryUseCase,
            loadSummaryUseCase: loadSummaryUseCase,
            voteUseCase: voteUseCase,
            closeVoteUseCase: closeVoteUseCase,
            deleteShouldIBuyUseCase: deleteShouldIBuyUseCase
        )
        self.comments = ShouldIBuyCommentsViewModel(
            shouldIBuyID: id,
            fetchCommentsUseCase: fetchCommentsUseCase,
            postCommentUseCase: postCommentUseCase,
            deleteCommentUseCase: deleteCommentUseCase
        )
        self.post.onVoteFailure = { [weak self] in
            self?.failureToast = FailureToast(.vote)
        }
        self.comments.onSendFailure = { [weak self] in
            self?.failureToast = FailureToast(.postComment)
        }
        self.comments.onDeleteFailure = { [weak self] in
            self?.failureToast = FailureToast(.temporary)
        }
    }
}

// MARK: - 불러오기

extension ShouldIBuyDetailViewModel {

    /// 처음 한 번만 글과 댓글을 불러온다.
    func loadIfNeeded() async {
        guard !self.didStartLoading else {
            return
        }

        self.didStartLoading = true
        await self.reload()
    }

    /// 글과 댓글을 동시에 불러온다. 한쪽이 실패해도 다른 쪽은 그대로 진행한다.
    /// 보던 내용이 있는데 실패하면 에러 토스트로 알리고, 둘 다 실패해도 한 번만 알린다.
    func reload() async {
        async let post = self.post.reload()
        async let comments = self.comments.reload()
        let results = await [post, comments]

        if results.contains(.failedKeepingContent) {
            self.failureToast = FailureToast(.temporary)
        }
    }
}

// MARK: - 화면 전환

extension ShouldIBuyDetailViewModel {

    /// 화면을 닫는다.
    func close() {
        self.onClose?()
    }

    /// 내 글의 더보기 메뉴를 띄운다.
    func showPostMenu() {
        self.destination = .menu([.closeVote, .deletePost])
    }

    /// 내 댓글의 더보기 메뉴를 띄운다.
    func showCommentMenu(id commentID: ShouldIBuyComment.ID) {
        self.destination = .menu([.deleteComment(commentID)])
    }

    /// 메뉴 대신, 고른 항목의 시트나 알럿을 띄운다.
    func selectMenuItem(_ item: ShouldIBuyMenuItem) {
        switch item {
        case .closeVote:
            guard let kind = self.post.loadState.value?.shouldIBuy.vote.kind else {
                return
            }

            self.destination = .closeVoteSheet(kind)
        case .deletePost:
            self.destination = .deletePostAlert
        case let .deleteComment(id):
            self.destination = .deleteCommentAlert(id)
        }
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
                self.failureToast = FailureToast(.temporary)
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
            self.failureToast = FailureToast(.temporary)
        }
    }

    /// 댓글 삭제를 확정한다. 알럿을 닫고 댓글 ViewModel에 지우게 한다.
    func confirmDeleteComment() {
        guard case let .deleteCommentAlert(commentID) = self.destination else {
            return
        }

        self.closeDestination()

        Task {
            await self.comments.delete(id: commentID)
        }
    }
}

// MARK: - ShouldIBuyDetailViewModel.Destination

extension ShouldIBuyDetailViewModel {

    /// 메뉴와 버튼으로 여는 시트와 알럿. 한 번에 하나만 뜬다.
    enum Destination: Equatable {

        /// 글이나 댓글의 더보기 메뉴.
        case menu([ShouldIBuyMenuItem])

        /// 결정을 고르며 마감하는 시트.
        case closeVoteSheet(Vote.Kind)

        /// 글 삭제 알럿.
        case deletePostAlert

        /// 그 댓글의 삭제 알럿.
        case deleteCommentAlert(ShouldIBuyComment.ID)
    }
}
