import Foundation
import Observation

import FeatureUtils
import FoundationExtension
import ShouldIBuyDomain

// MARK: - ShouldIBuyCommentsViewModel

/// 살까말까 상세의 댓글 영역 ViewModel.
@MainActor
@Observable
final class ShouldIBuyCommentsViewModel {

    /// 댓글 목록의 상태. 댓글은 오래된 순이다.
    private(set) var loadState: LoadState<[ShouldIBuyComment]> = .loading

    /// 입력창에 쓰고 있는 댓글.
    private(set) var commentText = ""

    /// 입력창에서 고른 댓글 공개 범위.
    private(set) var commentVisibility: ShouldIBuyComment.Visibility = .everyone

    /// 댓글을 보내고 응답을 기다리는 중인지.
    private(set) var isSendingComment = false

    /// 댓글을 올리지 못했을 때 할 일. 상세 ViewModel이 넣는다.
    @ObservationIgnored var onSendFailure: (() -> Void)?

    /// 댓글을 지우지 못했을 때 할 일. 상세 ViewModel이 넣는다.
    @ObservationIgnored var onDeleteFailure: (() -> Void)?

    /// 마지막 댓글 조회 작업. 조회한 적이 없으면 `nil`이다.
    @ObservationIgnored private var commentsTask: Task<ReloadResult, Never>?

    /// 댓글이 달린 살까말까의 식별자.
    private let shouldIBuyID: ShouldIBuy.ID

    /// 댓글을 가져오는 UseCase.
    private let fetchCommentsUseCase: any FetchCommentsUseCase

    /// 댓글을 올리는 UseCase.
    private let postCommentUseCase: any PostCommentUseCase

    /// 댓글을 지우는 UseCase.
    private let deleteCommentUseCase: any DeleteCommentUseCase

    /// 살까말까의 식별자와 UseCase를 받아 만든다.
    init(
        shouldIBuyID: ShouldIBuy.ID,
        fetchCommentsUseCase: any FetchCommentsUseCase,
        postCommentUseCase: any PostCommentUseCase,
        deleteCommentUseCase: any DeleteCommentUseCase
    ) {
        self.shouldIBuyID = shouldIBuyID
        self.fetchCommentsUseCase = fetchCommentsUseCase
        self.postCommentUseCase = postCommentUseCase
        self.deleteCommentUseCase = deleteCommentUseCase
    }
}

// MARK: - 불러오기

extension ShouldIBuyCommentsViewModel {

    /// 댓글을 불러온다. 진행 중인 조회는 취소한다.
    @discardableResult
    func reload() async -> ReloadResult {
        self.commentsTask?.cancel()
        self.loadState.startLoading()
        let task = Task {
            await self.fetchComments()
        }
        self.commentsTask = task
        return await task.value
    }

    /// 댓글을 가져와 상태에 반영한다. 취소된 조회는 반영하지 않는다.
    private func fetchComments() async -> ReloadResult {
        do {
            let comments = try await self.fetchCommentsUseCase.execute(shouldIBuyID: self.shouldIBuyID)
            guard !Task.isCancelled else {
                return .finished
            }

            self.loadState.receive(comments)
            return .finished
        } catch {
            guard !Task.isCancelled else {
                return .finished
            }

            self.loadState.fail()
            return self.loadState.isFailed ? .finished : .failedKeepingContent
        }
    }
}

// MARK: - 입력창

extension ShouldIBuyCommentsViewModel {

    /// 앞뒤 공백과 줄바꿈을 뺀 댓글. 예: "  추천해요  " → "추천해요".
    private var trimmedCommentText: String {
        self.commentText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 댓글을 올릴 수 있는지. 입력창이 비어 있거나 공백뿐일 때, 이미 보내는 중일 때 `false`다.
    var canSendComment: Bool {
        !self.isSendingComment && !self.trimmedCommentText.isEmpty
    }

    /// 쓰고 있는 댓글을 `text`로 바꾼다. 최대 글자 수를 넘으면 받지 않고 이전 글을 둔다.
    func updateCommentText(_ text: String) {
        guard text.count <= ShouldIBuyPolicy.maximumCommentLength else {
            return
        }

        self.commentText = text
    }

    /// 공개 범위를 전체 ↔ 멤버로 바꾼다.
    func toggleCommentVisibility() {
        self.commentVisibility = self.commentVisibility == .everyone ? .members : .everyone
    }

    /// 앞뒤 공백을 뺀 글을 댓글로 올린다. 성공하면 입력창을 비우고, 실패하면 쓴 글을 두고 알린다.
    func sendComment() async {
        guard self.canSendComment else {
            return
        }

        let sentText = self.commentText
        self.isSendingComment = true

        do {
            let postedComment = try await self.postCommentUseCase.execute(
                shouldIBuyID: self.shouldIBuyID,
                text: self.trimmedCommentText,
                visibility: self.commentVisibility
            )
            self.isSendingComment = false
            // 보내는 동안 고쳐 쓴 글은 지우지 않는다.
            if self.commentText == sentText {
                self.commentText.clear()
            }
            await self.append(postedComment)
        } catch {
            self.isSendingComment = false
            self.onSendFailure?()
        }
    }

    /// 올라간 댓글을 목록 끝에 붙인다. 받아 둔 목록이 없으면 목록을 다시 받는다.
    private func append(_ postedComment: ShouldIBuyComment) async {
        guard let comments = self.loadState.value else {
            await self.reload()
            return
        }

        self.loadState.receive(comments.filter { $0.id != postedComment.id } + [postedComment])
    }
}

// MARK: - 내 댓글 관리

extension ShouldIBuyCommentsViewModel {

    /// 내 댓글이나 대댓글을 지운다. 서버에서 지워지면 목록에서 뺀다.
    func delete(id commentID: ShouldIBuyComment.ID) async {
        do {
            try await self.deleteCommentUseCase.execute(id: commentID, shouldIBuyID: self.shouldIBuyID)
            guard let comments = self.loadState.value else {
                return
            }

            self.loadState.receive(self.removing(id: commentID, from: comments))
        } catch {
            self.onDeleteFailure?()
        }
    }

    /// 댓글이나 대댓글 하나를 뺀 목록. 댓글을 빼면 그 대댓글도 빠진다.
    private func removing(id: ShouldIBuyComment.ID, from comments: [ShouldIBuyComment]) -> [ShouldIBuyComment] {
        comments.filter { $0.id != id }.map { comment in
            ShouldIBuyComment(
                id: comment.id,
                isMine: comment.isMine,
                createdAt: comment.createdAt,
                body: comment.body,
                replies: comment.replies.filter { $0.id != id }
            )
        }
    }
}

// MARK: - 댓글 줄

extension ShouldIBuyCommentsViewModel {

    /// 대댓글을 포함한 댓글 수. 불러오기 전이면 `nil`이다.
    var commentCount: Int? {
        self.loadState.value?.reduce(0) { $0 + 1 + $1.replies.count }
    }

    /// 댓글을 화면에 보일 줄로 바꾼다. 대댓글은 부모 댓글 바로 뒤에 온다.
    func rows(for comments: [ShouldIBuyComment], kind: Vote.Kind) -> [ShouldIBuyCommentRow] {
        comments.flatMap { comment in
            [self.makeRow(comment, isReply: false, kind: kind)]
                + comment.replies.map { self.makeRow($0, isReply: true, kind: kind) }
        }
    }

    /// 댓글 한 줄을 만든다. 글 작성자의 댓글에는 투표 배지가 없다.
    private func makeRow(_ comment: ShouldIBuyComment, isReply: Bool, kind: Vote.Kind) -> ShouldIBuyCommentRow {
        switch comment.body {
        case let .visible(content):
            ShouldIBuyCommentRow(
                comment: comment,
                isReply: isReply,
                groupText: GroupNamesFormat.text(names: content.authorGroups.map(\.name)),
                voteBadge: content.isPostAuthor ? nil : self.voteBadge(content.authorVotedChoice, kind: kind)
            )
        case .private:
            ShouldIBuyCommentRow(comment: comment, isReply: isReply, groupText: nil, voteBadge: nil)
        }
    }

    /// 작성자의 투표를 배지로 바꾼다.
    private func voteBadge(_ choice: Vote.Choice?, kind: Vote.Kind) -> ShouldIBuyCommentRow.VoteBadge? {
        switch choice {
        case .buy:
            return .buy
        case .notBuy:
            return .notBuy
        case let .product(productID):
            guard case let .choice(products) = kind else {
                return nil
            }

            return products.firstIndex { $0.id == productID }.map { .option(index: $0) }
        case nil:
            return nil
        }
    }
}
