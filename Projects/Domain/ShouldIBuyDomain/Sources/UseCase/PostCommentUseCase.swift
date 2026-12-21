import Foundation

// MARK: - PostCommentUseCase

/// 살까말까에 댓글을 올리는 규약.
public protocol PostCommentUseCase: Sendable {

    /// 댓글을 올린다. 바뀐 댓글 수는 살까말까 구독으로 받는다.
    func execute(shouldIBuyID: ShouldIBuy.ID, text: String, visibility: ShouldIBuyComment.Visibility) async throws
}

// MARK: - PostCommentUseCaseImpl

/// 저장소에 댓글을 올리고 살까말까를 다시 받아 오는 구현.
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

    /// 댓글을 올리고, 댓글 수가 바뀐 살까말까를 다시 받아 온다.
    public func execute(
        shouldIBuyID: ShouldIBuy.ID,
        text: String,
        visibility: ShouldIBuyComment.Visibility
    ) async throws {
        try await self.commentRepository.addComment(shouldIBuyID: shouldIBuyID, text: text, visibility: visibility)
        // TODO: 서버 도입 후 다시 받기 실패를 따로 처리하기. 지금은 댓글은 올라갔는데 다시 받기만 실패해도 오류를 던져, 올라간 댓글이 실패로 보인다.
        try await self.shouldIBuyRepository.refreshSummary(id: shouldIBuyID)
    }
}
