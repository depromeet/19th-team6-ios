import Foundation

import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyCommentRepository

/// 살까말까 댓글을 메모리에 들고 있는 저장소. 서버가 생기기 전까지 쓴다.
/// 앱을 다시 켜면 처음 받은 댓글로 돌아간다.
///
/// 댓글을 올리면 살까말까 저장소의 댓글 수가 늘어, 목록(그룹 홈)을 구독하는 쪽도 바뀐 수를 받는다.
/// 올린 시점의 내 투표를 댓글에 붙이는 일과 함께, 서버가 할 일을 흉내 내는 것이다.
public actor InMemoryShouldIBuyCommentRepository {

    /// 들고 있는 댓글. 오래된 순이다.
    private var comments: [ShouldIBuyComment]

    /// 댓글을 올리는 나의 ID.
    private let currentUserID: String

    /// 댓글 수와 내 투표를 맞추는 살까말까 저장소.
    private let summaryRepository: InMemoryShouldIBuyRepository

    /// 살까말까 저장소를 받고 샘플 댓글을 들고 시작한다.
    public init(summaryRepository: InMemoryShouldIBuyRepository) {
        self.init(
            comments: Self.sampleComments,
            currentUserID: Self.sampleCurrentUserID,
            summaryRepository: summaryRepository
        )
    }

    /// 댓글, 나의 ID, 살까말까 저장소를 받아 만든다.
    public init(
        comments: [ShouldIBuyComment],
        currentUserID: String,
        summaryRepository: InMemoryShouldIBuyRepository
    ) {
        self.comments = comments
        self.currentUserID = currentUserID
        self.summaryRepository = summaryRepository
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
        let votedChoice = try await self.summaryRepository.myChoice(id: shouldIBuyID)
        self.comments.append(ShouldIBuyComment(
            id: UUID().uuidString,
            authorID: self.currentUserID,
            shouldIBuyID: shouldIBuyID,
            createdAt: Date(),
            content: .init(text: text, imageURL: nil),
            authorVotedChoice: votedChoice,
            visibility: visibility,
            isPrivate: false
        ))
        try await self.summaryRepository.increaseCommentCount(id: shouldIBuyID)
    }
}
