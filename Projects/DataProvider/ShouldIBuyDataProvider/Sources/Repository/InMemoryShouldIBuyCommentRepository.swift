import Foundation

import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyCommentRepository

/// 살까말까 댓글을 메모리에 들고 있는 저장소. 서버가 생기기 전까지 쓴다.
/// 앱을 다시 켜면 처음 받은 댓글로 돌아간다.
///
/// 댓글을 올리면 살까말까 저장소의 댓글 수를 늘리고, 올린 시점의 내 투표를 댓글에 붙인다. 서버가 할 일을 흉내 내는 것이다.
public actor InMemoryShouldIBuyCommentRepository {

    /// 들고 있는 댓글. 답글은 부모 댓글의 `replies`에 있다.
    private var comments: [ShouldIBuyComment]

    /// 다음에 올릴 댓글의 ID. 댓글을 지워도 줄지 않아서, 지운 댓글의 ID를 다시 쓰지 않는다.
    private var nextID: ShouldIBuyComment.ID

    /// 댓글을 올리는 나.
    private let me: SampleMember

    /// 댓글 수와 내 투표를 맞추는 살까말까 저장소.
    private let summaryRepository: InMemoryShouldIBuyRepository

    /// 살까말까 저장소를 받고 샘플 댓글을 들고 시작한다.
    public init(summaryRepository: InMemoryShouldIBuyRepository) {
        self.comments = Self.sampleComments
        self.nextID = (Self.sampleComments.flatMap { [$0] + $0.replies }.map(\.id).max() ?? 0) + 1
        self.me = .me
        self.summaryRepository = summaryRepository
    }

    /// 답글까지 한 줄로 펼친 모든 댓글.
    private var allComments: [ShouldIBuyComment] {
        self.comments.flatMap { [$0] + $0.replies }
    }

    /// 새 댓글의 ID. 서버가 ID를 발급하는 일을 흉내 낸다.
    private func makeID() -> ShouldIBuyComment.ID {
        self.nextID += 1
        return self.nextID - 1
    }
}

// MARK: - ShouldIBuyCommentRepository

extension InMemoryShouldIBuyCommentRepository: ShouldIBuyCommentRepository {

    /// 살까말까에 달린 댓글을 오래된 순으로 돌려준다.
    public func fetchComments(shouldIBuyID: ShouldIBuy.ID) async throws -> [ShouldIBuyComment] {
        self.comments
            .filter { $0.shouldIBuyID == shouldIBuyID }
            .sorted { $0.createdAt < $1.createdAt }
    }

    /// 내 댓글을 맨 뒤에 붙인다. 올린 시점의 내 투표를 붙이고, 살까말까의 댓글 수를 늘린다.
    public func addComment(
        shouldIBuyID: ShouldIBuy.ID,
        text: String,
        visibility: ShouldIBuyComment.Visibility
    ) async throws {
        let summary = try await self.summaryRepository.summary(id: shouldIBuyID)
        let sharedGroups = await self.summaryRepository.sharedGroups(id: shouldIBuyID)
        self.comments.append(ShouldIBuyComment(
            id: self.makeID(),
            isMine: true,
            shouldIBuyID: shouldIBuyID,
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
        ))
        try await self.summaryRepository.changeCommentCount(id: shouldIBuyID, by: 1)
    }

    /// 내 댓글이나 답글을 지운다. 댓글을 지우면 답글도 함께 지우고, 살까말까의 댓글 수를 지운 만큼 줄인다.
    /// 없는 댓글이나 남의 댓글이면 오류를 던진다.
    public func deleteComment(id: ShouldIBuyComment.ID) async throws {
        guard let comment = self.allComments.first(where: { $0.id == id }) else {
            throw InMemoryShouldIBuyCommentRepositoryError.notFound(id: id)
        }
        guard comment.isMine else {
            throw InMemoryShouldIBuyCommentRepositoryError.notAuthor(id: id)
        }

        self.comments = self.comments.removing(id: id)
        try await self.summaryRepository.changeCommentCount(id: comment.shouldIBuyID, by: -(1 + comment.replies.count))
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
