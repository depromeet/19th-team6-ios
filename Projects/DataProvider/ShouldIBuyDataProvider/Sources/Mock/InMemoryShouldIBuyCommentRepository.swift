import Foundation

import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyCommentRepository

/// 살까말까 댓글을 메모리에 들고 있는 데모용 저장소.
public actor InMemoryShouldIBuyCommentRepository {

    /// 살까말까별로 들고 있는 댓글.
    private var comments: [ShouldIBuy.ID: [ShouldIBuyComment]]

    /// 다음에 올릴 댓글의 ID.
    private var nextID: ShouldIBuyComment.ID

    /// 댓글을 올리는 나.
    private let me: SampleMember

    /// 댓글 수와 내 투표를 맞추는 살까말까 저장소.
    private let summaryRepository: InMemoryShouldIBuyRepository

    /// 살까말까 저장소를 받고 샘플 댓글을 들고 시작한다.
    public init(summaryRepository: InMemoryShouldIBuyRepository) {
        self.comments = Self.sampleComments
        self.nextID = (Self.sampleComments.values.flatMap(\.flattened).map(\.id).max() ?? 0) + 1
        self.me = .me
        self.summaryRepository = summaryRepository
    }

    /// 새 댓글의 ID를 만든다.
    private func makeID() -> ShouldIBuyComment.ID {
        self.nextID += 1
        return self.nextID - 1
    }
}

// MARK: - ShouldIBuyCommentRepository

extension InMemoryShouldIBuyCommentRepository: ShouldIBuyCommentRepository {

    /// 댓글을 오래된 순으로 가져온다.
    public func fetchComments(shouldIBuyID: ShouldIBuy.ID) async throws -> [ShouldIBuyComment] {
        (self.comments[shouldIBuyID] ?? []).sorted { $0.createdAt < $1.createdAt }
    }

    /// 내 댓글을 목록 끝에 붙이고 댓글 수를 늘린다.
    public func addComment(
        shouldIBuyID: ShouldIBuy.ID,
        text: String,
        visibility: ShouldIBuyComment.Visibility
    ) async throws -> ShouldIBuyComment {
        let summary = try await self.summaryRepository.summary(id: shouldIBuyID)
        let sharedGroups = await self.summaryRepository.sharedGroups(id: shouldIBuyID)
        let comment = ShouldIBuyComment(
            id: self.makeID(),
            isMine: true,
            createdAt: Date(),
            visibility: visibility,
            body: .visible(.init(
                author: self.me.profile,
                isPostAuthor: summary.isMine,
                authorGroups: self.me.groups(in: sharedGroups),
                authorVotedChoice: summary.myChoice,
                text: text,
                imageURLs: []
            )),
            replies: []
        )
        self.comments[shouldIBuyID, default: []].append(comment)
        try await self.summaryRepository.changeCommentCount(id: shouldIBuyID, by: 1)

        return comment
    }

    /// 내 댓글이나 대댓글을 지우고 댓글 수를 줄인다.
    /// 없는 댓글이거나 남의 댓글이면 오류를 던진다.
    public func deleteComment(id: ShouldIBuyComment.ID, shouldIBuyID: ShouldIBuy.ID) async throws {
        let comments = self.comments[shouldIBuyID] ?? []
        guard let comment = comments.flattened.first(where: { $0.id == id }) else {
            throw InMemoryShouldIBuyCommentRepositoryError.notFound(id: id)
        }
        guard comment.isMine else {
            throw InMemoryShouldIBuyCommentRepositoryError.notAuthor(id: id)
        }

        let remainingComments = self.removing(id: id, from: comments)
        self.comments[shouldIBuyID] = remainingComments
        try await self.summaryRepository.changeCommentCount(
            id: shouldIBuyID,
            by: remainingComments.flattened.count - comments.flattened.count
        )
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

// MARK: - 댓글 목록

private extension [ShouldIBuyComment] {

    /// 댓글과 대댓글을 한 줄로 편 목록.
    var flattened: [ShouldIBuyComment] {
        self.flatMap { [$0] + $0.replies }
    }
}

// MARK: - InMemoryShouldIBuyCommentRepositoryError

/// 메모리 저장소가 서버 대신 던지는 오류.
enum InMemoryShouldIBuyCommentRepositoryError: Error {

    /// 없는 댓글이다.
    case notFound(id: ShouldIBuyComment.ID)

    /// 내 댓글이 아니라 지울 수 없다.
    case notAuthor(id: ShouldIBuyComment.ID)
}
