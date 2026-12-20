import Foundation

// MARK: - PostCommentUseCase

/// 살까말까에 댓글을 올리는 규약.
public protocol PostCommentUseCase: Sendable {

    /// 댓글을 올린다.
    func execute(shouldIBuyID: ShouldIBuy.ID, text: String, visibility: ShouldIBuyComment.Visibility) async throws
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

    /// 저장소에 댓글을 올린다.
    public func execute(
        shouldIBuyID: ShouldIBuy.ID,
        text: String,
        visibility: ShouldIBuyComment.Visibility
    ) async throws {
        try await self.repository.addComment(shouldIBuyID: shouldIBuyID, text: text, visibility: visibility)
    }
}
