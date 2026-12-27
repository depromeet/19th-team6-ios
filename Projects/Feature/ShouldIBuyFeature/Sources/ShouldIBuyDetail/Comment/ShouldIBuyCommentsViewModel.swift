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
    var commentText = ""

    /// 입력창에서 고른 댓글 공개 범위.
    private(set) var commentVisibility: ShouldIBuyComment.Visibility = .everyone

    /// 마지막 댓글 조회 작업. 조회한 적이 없으면 `nil`이다.
    @ObservationIgnored private var commentsTask: Task<Void, Never>?

    /// 댓글이 달린 살까말까의 식별자.
    private let shouldIBuyID: ShouldIBuy.ID

    /// 댓글을 가져오는 UseCase.
    private let fetchComments: any FetchCommentsUseCase

    /// 댓글을 올리는 UseCase.
    private let postComment: any PostCommentUseCase

    /// 댓글을 지우는 UseCase.
    private let deleteComment: any DeleteCommentUseCase

    /// 살까말까의 식별자와 UseCase를 받아 만든다.
    init(
        shouldIBuyID: ShouldIBuy.ID,
        fetchComments: any FetchCommentsUseCase,
        postComment: any PostCommentUseCase,
        deleteComment: any DeleteCommentUseCase
    ) {
        self.shouldIBuyID = shouldIBuyID
        self.fetchComments = fetchComments
        self.postComment = postComment
        self.deleteComment = deleteComment
    }
}

// MARK: - 불러오기

extension ShouldIBuyCommentsViewModel {

    /// 댓글을 불러온다. 진행 중인 조회는 취소한다.
    func reload() async {
        self.commentsTask?.cancel()
        self.loadState.startLoading()
        let task = Task {
            await self.loadComments()
        }
        self.commentsTask = task
        await task.value
    }

    /// 댓글을 가져와 상태에 반영한다. 취소된 조회는 반영하지 않는다.
    private func loadComments() async {
        do {
            let comments = try await self.fetchComments.execute(shouldIBuyID: self.shouldIBuyID)
            guard !Task.isCancelled else { return }

            self.loadState.receive(comments)
        } catch {
            guard !Task.isCancelled else { return }

            self.loadState.fail()
            // TODO: 실패 안내 디자인이 정해지면 토스트로 알린다.
            print("살까말까 댓글을 불러오지 못했다")
        }
    }
}

// MARK: - 입력창

extension ShouldIBuyCommentsViewModel {

    /// 댓글을 올릴 수 있는지. 입력창이 비어 있으면 `false`다.
    var canSendComment: Bool {
        !self.commentText.isEmpty
    }

    /// 공개 범위를 전체 ↔ 멤버로 바꾼다.
    func toggleCommentVisibility() {
        self.commentVisibility = self.commentVisibility == .everyone ? .members : .everyone
    }

    /// 입력창의 글을 댓글로 올리고 입력창을 비운다.
    func sendComment() async {
        guard self.canSendComment else { return }

        let text = self.commentText
        self.commentText.clear()

        // TODO: 내 프로필을 앱에서 알 수 있게 되면 낙관적 업데이트로 바꾼다.
        do {
            let postedComment = try await self.postComment.execute(
                shouldIBuyID: self.shouldIBuyID,
                text: text,
                visibility: self.commentVisibility
            )
            self.append(postedComment)
        } catch {
            // TODO: 실패 안내 디자인이 정해지면 토스트로 알린다.
            print("댓글을 올리지 못했다")
        }
    }

    /// 올라간 댓글을 목록 끝에 붙인다.
    private func append(_ postedComment: ShouldIBuyComment) {
        guard let comments = self.loadState.value else { return }

        self.loadState.receive(comments.filter { $0.id != postedComment.id } + [postedComment])
    }
}

// MARK: - 내 댓글 관리

extension ShouldIBuyCommentsViewModel {

    /// 내 댓글이나 대댓글을 지운다. 서버에서 지워지면 목록에서 뺀다.
    func delete(id commentID: ShouldIBuyComment.ID) async {
        do {
            try await self.deleteComment.execute(id: commentID, shouldIBuyID: self.shouldIBuyID)

            guard let comments = self.loadState.value else { return }

            self.loadState.receive(self.removing(id: commentID, from: comments))
        } catch {
            // TODO: 실패 안내 디자인이 정해지면 토스트로 알린다.
            print("댓글을 지우지 못했다")
        }
    }

    /// 댓글이나 대댓글 하나를 뺀 목록. 댓글을 빼면 그 대댓글도 빠진다.
    private func removing(id: ShouldIBuyComment.ID, from comments: [ShouldIBuyComment]) -> [ShouldIBuyComment] {
        comments.filter { $0.id != id }.map { comment in
            ShouldIBuyComment(
                id: comment.id,
                isMine: comment.isMine,
                createdAt: comment.createdAt,
                visibility: comment.visibility,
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
            guard case let .choice(products) = kind else { return nil }
            return products.firstIndex { $0.id == productID }.map { .option(index: $0) }
        case nil:
            return nil
        }
    }
}
