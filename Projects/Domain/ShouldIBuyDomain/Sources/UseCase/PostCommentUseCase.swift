import Foundation

// MARK: - PostCommentUseCase

/// 살까말까에 댓글을 올리는 규약.
public protocol PostCommentUseCase: Sendable {

    /// 댓글을 올리고, 올라간 댓글을 돌려준다.
    func execute(
        shouldIBuyID: ShouldIBuy.ID,
        text: String,
        visibility: ShouldIBuyComment.Visibility
    ) async throws -> ShouldIBuyComment
}

// MARK: - PostCommentUseCaseImpl

/// 저장소에 댓글을 올리는 구현.
public struct PostCommentUseCaseImpl {

    /// 댓글 저장소.
    private let repository: any ShouldIBuyCommentRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyCommentRepository) {
        self.repository = repository
    }
}

// MARK: - PostCommentUseCase

extension PostCommentUseCaseImpl: PostCommentUseCase {

    /// 저장소에 댓글을 올리고, 올라간 댓글을 그대로 돌려준다.
    public func execute(
        shouldIBuyID: ShouldIBuy.ID,
        text: String,
        visibility: ShouldIBuyComment.Visibility
    ) async throws -> ShouldIBuyComment {
        try await self.repository.addComment(shouldIBuyID: shouldIBuyID, text: text, visibility: visibility)
    }
}
