import Foundation

import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyCommentRepository

/// 살까말까 댓글을 메모리에 들고 있는 저장소. 서버가 생기기 전까지 쓴다.
/// 앱을 다시 켜면 처음 받은 댓글로 돌아간다.
///
/// 댓글을 올리면 살까말까 저장소의 댓글 수를 늘리고, 올린 시점의 내 투표를 댓글에 붙인다. 서버가 할 일을 흉내 내는 것이다.
public actor InMemoryShouldIBuyCommentRepository {

    /// 들고 있는 댓글. 오래된 순이다.
    private var comments: [ShouldIBuyComment]

    /// 댓글을 올리는 나.
    private let me: SampleMember

    /// 댓글 수와 내 투표를 맞추는 살까말까 저장소.
    private let summaryRepository: InMemoryShouldIBuyRepository

    /// 살까말까 저장소를 받고 샘플 댓글을 들고 시작한다.
    public init(summaryRepository: InMemoryShouldIBuyRepository) {
        self.comments = Self.sampleComments
        self.me = .me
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
        let summary = try await self.summaryRepository.summary(id: shouldIBuyID)
        let isMyPost = summary.shouldIBuy.author.id == self.me.profile.id
        self.comments.append(ShouldIBuyComment(
            id: UUID().uuidString,
            author: self.me.profile,
            isPostAuthor: isMyPost,
            authorGroups: self.me.groups(in: summary.shouldIBuy.groupIDs, isMyPost: isMyPost),
            shouldIBuyID: shouldIBuyID,
            createdAt: Date(),
            content: .init(text: text, imageURL: nil),
            authorVotedChoice: summary.myChoice,
            visibility: visibility,
            isPrivate: false
        ))
        try await self.summaryRepository.increaseCommentCount(id: shouldIBuyID)
    }
}
