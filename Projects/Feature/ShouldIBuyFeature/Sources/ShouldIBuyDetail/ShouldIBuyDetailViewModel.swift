import Combine
import Foundation
import Observation

import ShouldIBuyDomain

// MARK: - ShouldIBuyDetailViewModel

/// 살까말까 상세 화면 전체를 대표한다. 살까말까 구독, 화면 전환(`destination`), 화면 닫기, 불러오기 순서를 맡는다.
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

    /// 식별자와 UseCase를 받아 글 영역과 댓글 영역의 ViewModel을 만들고, 살까말까 구독을 시작한다.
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
        self.post = ShouldIBuyPostViewModel(
            id: id,
            vote: vote,
            closeVote: closeVote,
            deleteShouldIBuy: deleteShouldIBuy
        )
        self.comments = ShouldIBuyCommentsViewModel(
            id: id,
            fetchComments: fetchComments,
            postComment: postComment,
            deleteComment: deleteComment
        )
        self.comments.onOpenMenu = { [weak self] commentID in
            self?.showCommentMenu(id: commentID)
        }
        self.bind()
    }

    /// 살까말까 구독을 시작한다. 받은 살까말까를 글 영역과 댓글 영역에 넘긴다.
    private func bind() {
        self.observeSummary.execute(id: self.id)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] summary in
                self?.post.update(summary)
                self?.comments.update(summary)
            }
            .store(in: &self.cancellables)
    }
}

// MARK: - 불러오기

extension ShouldIBuyDetailViewModel {

    /// 처음 한 번만 불러온다. 같은 요청을 다시 보내지 않는다.
    func loadIfNeeded() async {
        guard !self.didStartLoading else { return }

        self.didStartLoading = true
        await self.reload()
    }

    /// 살까말까와 댓글을 함께 다시 불러온다. 서로 기다리지 않아서 먼저 도착한 쪽이 먼저 보인다.
    func reload() async {
        async let summaryReload: Void = self.reloadSummary()
        async let commentsReload: Void = self.comments.reload()
        _ = await (summaryReload, commentsReload)
    }

    /// 살까말까를 다시 받아 오게 한다. 결과는 구독으로 받는다.
    private func reloadSummary() async {
        // TODO: 서버 도입 후 조회 실패 처리하기 (공통 에러 처리 논의 필요). 지금은 실패하면 기존 값을 유지한다.
        try? await self.loadSummary.execute(id: self.id)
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
        self.destination = .postMenu(isAskingDelete: false)
    }

    /// 글 메뉴를 둔 채 그 위에 글 삭제 알럿을 띄운다.
    func askDeletePost() {
        self.destination = .postMenu(isAskingDelete: true)
    }

    /// 내 댓글 더보기 메뉴를 띄운다. 댓글 ViewModel의 `onOpenMenu`로 들어온다.
    func showCommentMenu(id commentID: ShouldIBuyComment.ID) {
        self.destination = .commentMenu(commentID, isAskingDelete: false)
    }

    /// 글 메뉴 대신 결정 선택 시트를 띄운다. 살까말까를 받기 전이면 메뉴만 닫는다.
    func showCloseVoteSheet() {
        guard let kind = self.post.summary?.shouldIBuy.vote.kind else {
            self.destination = nil
            return
        }

        self.destination = .closeVoteSheet(kind)
    }

    /// 댓글 메뉴를 둔 채 그 위에 댓글 삭제 알럿을 띄운다.
    func askDeleteComment() {
        guard case let .commentMenu(commentID, _) = self.destination else { return }

        self.destination = .commentMenu(commentID, isAskingDelete: true)
    }

    /// 메뉴 위의 삭제 알럿만 닫고 메뉴로 돌아간다.
    func dismissDeleteAlert() {
        switch self.destination {
        case .postMenu:
            self.destination = .postMenu(isAskingDelete: false)
        case let .commentMenu(commentID, _):
            self.destination = .commentMenu(commentID, isAskingDelete: false)
        case .closeVoteSheet, nil:
            break
        }
    }

    /// 띄운 시트와 알럿을 모두 닫는다. 결정 선택을 닫아도 마감하지 않고 상세 화면에 남는다.
    func dismiss() {
        self.destination = nil
    }
}

// MARK: - 확정

extension ShouldIBuyDetailViewModel {

    /// 글 삭제를 확정한다. 알럿과 메뉴를 바로 닫아 두 번 눌리지 않게 하고, 지운 뒤 화면을 닫는다.
    /// 닫는 일은 부르는 즉시 끝나므로, View가 닫힘의 움직임을 정할 수 있다.
    func confirmDeletePost() {
        self.destination = nil
        Task {
            guard await (try? self.post.delete()) != nil else { return }

            self.close()
        }
    }

    /// 고른 결정으로 마감을 확정한다. 시트를 먼저 닫아 두 번 눌리지 않게 하고, 마감한 뒤 화면을 닫는다.
    func confirmCloseVote(_ decision: Vote.Decision) async {
        self.destination = nil
        guard await (try? self.post.closeVote(with: decision)) != nil else { return }

        self.close()
    }

    /// 댓글 삭제를 확정한다. 알럿과 메뉴를 바로 닫고 댓글 ViewModel에 지우게 한다.
    /// 닫는 일은 부르는 즉시 끝나므로, View가 닫힘의 움직임을 정할 수 있다.
    func confirmDeleteComment() {
        guard case let .commentMenu(commentID, true) = self.destination else { return }

        self.destination = nil
        Task {
            await self.comments.delete(id: commentID)
        }
    }
}

// MARK: - ShouldIBuyDetailViewModel.Destination

extension ShouldIBuyDetailViewModel {

    /// 상세 화면에서 띄우는 시트와 알럿. 시트는 한 번에 하나이고, 삭제 알럿은 메뉴 위에만 뜬다.
    enum Destination: Equatable {

        /// 내 글 더보기 메뉴(수정하기, 투표 마감하기, 삭제하기, 닫기). `isAskingDelete`면 메뉴 위에 삭제 알럿을 띄운다.
        case postMenu(isAskingDelete: Bool)

        /// 결정을 고르며 마감하는 시트. 투표 종류로 선택지를 만든다.
        case closeVoteSheet(Vote.Kind)

        /// 내 댓글 더보기 메뉴(댓글 삭제하기, 닫기). `isAskingDelete`면 메뉴 위에 그 댓글의 삭제 알럿을 띄운다.
        case commentMenu(ShouldIBuyComment.ID, isAskingDelete: Bool)
    }
}
