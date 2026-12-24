import Foundation

// MARK: - PostCommentUseCase

/// 살까말까에 댓글을 올리는 규약.
public protocol PostCommentUseCase: Sendable {

    /// 댓글을 올린다. 바뀐 댓글 수는 살까말까 구독으로 받는다.
    func execute(shouldIBuyID: ShouldIBuy.ID, text: String, visibility: ShouldIBuyComment.Visibility) async throws
}

// MARK: - PostCommentUseCaseImpl

/// 저장소에 댓글을 올리고 살까말까를 받아 오는 구현.
public struct PostCommentUseCaseImpl {

    /// 댓글 저장소.
    private let commentRepository: any ShouldIBuyCommentRepository

    /// 살까말까 저장소.
    private let shouldIBuyRepository: any ShouldIBuyRepository

    /// 저장소를 받아 만든다.
    public init(
        commentRepository: any ShouldIBuyCommentRepository,
        shouldIBuyRepository: any ShouldIBuyRepository
    ) {
        self.commentRepository = commentRepository
        self.shouldIBuyRepository = shouldIBuyRepository
    }
}

// MARK: - PostCommentUseCase

extension PostCommentUseCaseImpl: PostCommentUseCase {

    /// 댓글을 올리고, 댓글 수가 바뀐 살까말까를 받아 온다.
    public func execute(
        shouldIBuyID: ShouldIBuy.ID,
        text: String,
        visibility: ShouldIBuyComment.Visibility
    ) async throws {
        try await self.commentRepository.addComment(shouldIBuyID: shouldIBuyID, text: text, visibility: visibility)
        // 댓글은 이미 반영됐으므로, 받아 오기만 실패하면 오류로 보지 않는다. 댓글 수는 다음에 받아 올 때 맞는다.
        try? await self.shouldIBuyRepository.loadSummary(id: shouldIBuyID)
    }
}
