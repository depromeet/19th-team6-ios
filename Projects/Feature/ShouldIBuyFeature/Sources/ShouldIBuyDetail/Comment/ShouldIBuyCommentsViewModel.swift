import Foundation
import Observation

import FeatureUtils
import FoundationExtension
import ShouldIBuyDomain

// MARK: - ShouldIBuyCommentsViewModel

/// 살까말까 상세 화면의 댓글 영역(목록, 입력창)의 상태와 사용자 액션을 담당한다.
@MainActor
@Observable
final class ShouldIBuyCommentsViewModel {

    /// 살까말까 요약. 받기 전이면 `nil`이다.
    private(set) var summary: ShouldIBuySummary?

    /// 불러온 댓글. 오래된 순이고, 불러오기 전이면 빈 배열이다.
    private(set) var comments: [ShouldIBuyComment] = []

    /// 입력창에 쓰고 있는 댓글.
    var commentText = ""

    /// 입력창에서 고른 댓글 공개 범위.
    private(set) var commentVisibility: ShouldIBuyComment.Visibility = .everyone

    /// 지금 띄운 댓글 메뉴나 삭제 확인 팝업. 아무것도 띄우지 않았으면 `nil`이다.
    private(set) var presentation: Presentation?

    /// 메뉴가 다 닫힌 뒤 띄울 화면. 없으면 `nil`이다.
    @ObservationIgnored private var pendingPresentation: Presentation?

    /// 진행 중인 댓글 조회 작업. 새 조회를 시작하면 취소해서 늦게 온 이전 응답을 버린다.
    @ObservationIgnored private var commentsTask: Task<Void, Never>?

    /// 댓글이 달린 살까말까의 식별자.
    private let id: ShouldIBuy.ID

    /// 댓글을 가져오는 UseCase.
    private let fetchComments: any FetchCommentsUseCase

    /// 댓글을 올리는 UseCase.
    private let postComment: any PostCommentUseCase

    /// 댓글을 지우는 UseCase.
    private let deleteComment: any DeleteCommentUseCase

    /// 식별자와 UseCase를 받아 만든다.
    init(
        id: ShouldIBuy.ID,
        fetchComments: any FetchCommentsUseCase,
        postComment: any PostCommentUseCase,
        deleteComment: any DeleteCommentUseCase
    ) {
        self.id = id
        self.fetchComments = fetchComments
        self.postComment = postComment
        self.deleteComment = deleteComment
    }
}

// MARK: - 불러오기

extension ShouldIBuyCommentsViewModel {

    /// 상세 화면이 받은 살까말까로 바꾼다.
    func update(_ summary: ShouldIBuySummary) {
        self.summary = summary
    }

    /// 댓글을 불러온다. 진행 중인 조회가 있으면 취소하고 새로 시작한다.
    func reload() async {
        self.commentsTask?.cancel()
        self.commentsTask = Task {
            await self.loadComments()
        }
        await self.commentsTask?.value
    }

    /// 댓글을 가져온다. 취소되면 화면에 반영하지 않고, 더 새로운 조회가 대신한다.
    private func loadComments() async {
        // TODO: 서버 도입 후 조회 실패 처리하기 (공통 에러 처리 논의 필요). 지금은 실패하면 빈 값으로 둔다.
        let comments = await (try? self.fetchComments.execute(shouldIBuyID: self.id)) ?? []
        guard !Task.isCancelled else { return }

        self.comments = comments
    }
}

// MARK: - 입력창

extension ShouldIBuyCommentsViewModel {

    /// 입력창의 글이 올릴 수 있는 상태인지. 비어 있으면 올릴 수 없다.
    var canSendComment: Bool {
        !self.commentText.isEmpty
    }

    /// 입력창의 공개 범위를 전체 ↔ 멤버로 바꾼다.
    func toggleCommentVisibility() {
        self.commentVisibility = self.commentVisibility == .everyone ? .members : .everyone
    }

    /// 입력창의 글을 입력한 그대로 댓글로 올리고 댓글 목록을 다시 불러온다. 입력창은 바로 비우고, 실패하면 글을 되돌린다.
    func sendComment() async {
        guard self.canSendComment else { return }

        let text = self.commentText
        self.commentText.clear()

        do {
            try await self.postComment.execute(shouldIBuyID: self.id, text: text, visibility: self.commentVisibility)
        } catch {
            // TODO: 서버 도입 후 전송 실패를 사용자에게 알리기 (공통 에러 처리 논의 필요). 지금은 글만 되돌리고, 그사이 새로 입력한 글은 덮어쓴다.
            self.commentText = text
            return
        }

        await self.reload()
    }
}

// MARK: - 내 댓글 관리

extension ShouldIBuyCommentsViewModel {

    /// 내 댓글의 더보기 메뉴를 띄운다.
    func showMenu(for commentID: ShouldIBuyComment.ID) {
        self.presentation = .menu(commentID)
    }

    /// 더보기 메뉴를 닫고, 다 닫힌 뒤 `showPendingPresentation()`이 삭제 확인 팝업을 띄우게 한다.
    /// 메뉴가 닫히는 도중에 띄우면 팝업이 메뉴가 닫힌 뒤로 미뤄지면서 아래에서 올라오는 움직임이 붙는다.
    func askDelete() {
        guard case let .menu(commentID) = self.presentation else { return }

        self.pendingPresentation = .deleteConfirmation(commentID)
        self.presentation = nil
    }

    /// 미뤄 둔 화면이 있으면 띄운다. 메뉴 시트가 다 닫힌 뒤 부른다.
    func showPendingPresentation() {
        guard let pending = self.pendingPresentation else { return }

        self.pendingPresentation = nil
        self.presentation = pending
    }

    /// 띄운 메뉴나 팝업을 닫는다.
    func dismiss() {
        self.pendingPresentation = nil
        self.presentation = nil
    }

    /// 확인한 댓글을 지운다. 목록에서 먼저 빼고, 실패하면 이전 목록으로 되돌린다. 댓글 수는 구독으로 받는다.
    func delete() async {
        guard case let .deleteConfirmation(commentID) = self.presentation else { return }

        let previousComments = self.comments
        self.comments.removeAll { $0.id == commentID }
        self.presentation = nil

        do {
            try await self.deleteComment.execute(id: commentID, shouldIBuyID: self.id)
        } catch {
            // TODO: 서버 도입 후 삭제 실패 시 화면 처리 정하기. 지금은 목록만 되돌린다.
            self.comments = previousComments
        }
    }
}

// MARK: - ShouldIBuyCommentsViewModel.Presentation

extension ShouldIBuyCommentsViewModel {

    /// 지금 띄운 화면. 어느 댓글에 대한 것인지 함께 담는다.
    enum Presentation: Equatable {

        /// 내 댓글의 더보기 메뉴.
        case menu(ShouldIBuyComment.ID)

        /// 삭제 확인 팝업.
        case deleteConfirmation(ShouldIBuyComment.ID)
    }
}

// MARK: - 댓글 줄

extension ShouldIBuyCommentsViewModel {

    /// 헤더에 보일 댓글 개수. 살까말까를 받기 전이면 `0`이다.
    var commentCount: Int {
        self.summary?.commentCount ?? 0
    }

    /// 불러온 댓글을 글에 맞춰 한 줄씩 만든다. 살까말까를 받기 전이면 빈 배열이다.
    var rows: [ShouldIBuyCommentRow] {
        guard let kind = self.summary?.shouldIBuy.vote.kind else { return [] }

        return self.comments.map { self.makeRow($0, kind: kind) }
    }

    /// 댓글 한 줄을 만든다. 글 작성자의 댓글에는 투표 배지를 붙이지 않는다.
    private func makeRow(_ comment: ShouldIBuyComment, kind: Vote.Kind) -> ShouldIBuyCommentRow {
        ShouldIBuyCommentRow(
            comment: comment,
            groupText: GroupNamesFormat.text(names: comment.authorGroups.map(\.name)),
            voteBadge: comment.isPostAuthor ? nil : self.voteBadge(comment.authorVotedChoice, kind: kind)
        )
    }

    /// 작성자가 투표한 쪽을 배지로 바꾼다. A/B는 몇 번째 상품인지만 담고, 글자는 화면이 정한다.
    private func voteBadge(_ choice: Vote.Choice?, kind: Vote.Kind) -> ShouldIBuyCommentRow.VoteBadge? {
        switch choice {
        case .buy:
            return .buy
        case .notBuy:
            return .notBuy
        case let .product(productID):
            guard case let .choice(products) = kind else { return nil }
            return products.firstIndex { $0.id == productID }.map { .option(index: $0) }
        case nil:
            return nil
        }
    }
}
