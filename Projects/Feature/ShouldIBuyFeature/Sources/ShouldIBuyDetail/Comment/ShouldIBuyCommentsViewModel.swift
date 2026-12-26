import Foundation
import Observation

import FeatureUtils
import FoundationExtension
import ShouldIBuyDomain

// MARK: - ShouldIBuyCommentsViewModel

/// 살까말까 상세 화면의 댓글 영역(목록, 입력창)의 상태와 동작을 담당한다. 내 댓글 삭제도 한다.
/// 메뉴, 알럿은 모른다. 그런 화면 전환은 상세 ViewModel이 맡는다.
@MainActor
@Observable
final class ShouldIBuyCommentsViewModel {

    /// 댓글이 달린 살까말까.
    private(set) var summary: ShouldIBuySummary

    /// 불러온 댓글. 오래된 순이고, 불러오기 전이면 빈 배열이다.
    private(set) var comments: [ShouldIBuyComment] = []

    /// 입력창에 쓰고 있는 댓글.
    var commentText = ""

    /// 입력창에서 고른 댓글 공개 범위.
    private(set) var commentVisibility: ShouldIBuyComment.Visibility = .everyone

    /// 마지막 댓글 조회 작업. 조회한 적이 없으면 `nil`이다. 새 조회를 시작하면 취소해서 늦게 온 이전 응답을 버린다.
    @ObservationIgnored private var commentsTask: Task<Void, Never>?

    /// 댓글을 가져오는 UseCase.
    private let fetchComments: any FetchCommentsUseCase

    /// 댓글을 올리는 UseCase.
    private let postComment: any PostCommentUseCase

    /// 댓글을 지우는 UseCase.
    private let deleteComment: any DeleteCommentUseCase

    /// 처음 받은 살까말까와 UseCase를 받아 만든다.
    init(
        summary: ShouldIBuySummary,
        fetchComments: any FetchCommentsUseCase,
        postComment: any PostCommentUseCase,
        deleteComment: any DeleteCommentUseCase
    ) {
        self.summary = summary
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

    /// 처음 한 번만 댓글을 불러온다. 댓글 영역이 화면에 나타날 때 부른다.
    func loadIfNeeded() async {
        guard self.commentsTask == nil else { return }

        await self.reload()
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
        let comments = await (try? self.fetchComments.execute(shouldIBuyID: self.summary.shouldIBuy.id)) ?? []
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

    /// 입력창의 글을 입력한 그대로 댓글로 올리고, 올라간 댓글을 목록 끝에 붙인다. 입력창은 바로 비우고, 실패하면 글을 되돌린다.
    func sendComment() async {
        guard self.canSendComment else { return }

        let text = self.commentText
        self.commentText.clear()

        // TODO: 낙관적 업데이트가 필요하다. 지금은 서버 응답이 와야 내 댓글이 보인다. 앱이 내 이름과 사진을 들고 있어야 먼저 보여 줄 수 있다.
        do {
            let postedComment = try await self.postComment.execute(
                shouldIBuyID: self.summary.shouldIBuy.id,
                text: text,
                visibility: self.commentVisibility
            )
            self.append(postedComment)
        } catch {
            // TODO: 서버 도입 후 전송 실패를 사용자에게 알리기 (공통 에러 처리 논의 필요). 지금은 글만 되돌리고, 그사이 새로 입력한 글은 덮어쓴다.
            self.commentText = text
        }
    }

    /// 올라간 댓글을 목록 끝에 붙인다. 그사이 새로 불러온 목록에 이미 있으면 하나만 남긴다.
    private func append(_ postedComment: ShouldIBuyComment) {
        self.comments = self.comments.filter { $0.id != postedComment.id } + [postedComment]
    }
}

// MARK: - 내 댓글 관리

extension ShouldIBuyCommentsViewModel {

    /// 댓글을 지운다. 지워지면 목록에서 빼고, 실패하면 목록을 그대로 둔다. 목록에 없으면 아무것도 하지 않는다.
    func delete(id commentID: ShouldIBuyComment.ID) async {
        guard self.comments.contains(where: { $0.id == commentID }) else { return }

        // TODO: 낙관적 업데이트가 필요하다. 지금은 서버 응답이 와야 목록과 댓글 수에서 빠진다.
        do {
            try await self.deleteComment.execute(id: commentID, shouldIBuyID: self.summary.shouldIBuy.id)
            self.comments.removeAll { $0.id == commentID }
        } catch {
            // TODO: 서버 도입 후 삭제 실패 시 화면 처리 정하기. 지금은 실패를 버리고 목록을 그대로 둔다.
        }
    }
}

// MARK: - 댓글 줄

extension ShouldIBuyCommentsViewModel {

    // TODO: 답글을 다루기 시작하면 답글도 함께 센다.

    /// 헤더에 보일 댓글 개수. 불러온 댓글에서 세고, 불러오기 전이면 `0`이다.
    var commentCount: Int {
        self.comments.count
    }

    /// 불러온 댓글을 글에 맞춰 한 줄씩 만든다.
    var rows: [ShouldIBuyCommentRow] {
        let kind = self.summary.shouldIBuy.vote.kind
        return self.comments.map { self.makeRow($0, kind: kind) }
    }

    /// 댓글 한 줄을 만든다. 글 작성자의 댓글에는 투표 배지를 붙이지 않는다. 볼 수 없는 댓글에는 그룹과 배지가 없다.
    private func makeRow(_ comment: ShouldIBuyComment, kind: Vote.Kind) -> ShouldIBuyCommentRow {
        switch comment.body {
        case let .visible(content):
            ShouldIBuyCommentRow(
                comment: comment,
                groupText: GroupNamesFormat.text(names: content.authorGroups.map(\.name)),
                voteBadge: content.isPostAuthor ? nil : self.voteBadge(content.authorVotedChoice, kind: kind)
            )
        case .private:
            ShouldIBuyCommentRow(comment: comment, groupText: nil, voteBadge: nil)
        }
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
