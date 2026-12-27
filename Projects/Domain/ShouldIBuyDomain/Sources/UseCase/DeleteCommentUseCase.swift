import Foundation

// MARK: - DeleteCommentUseCase

/// 작성자가 자기 댓글을 지우는 규약.
public protocol DeleteCommentUseCase: Sendable {

    /// 댓글을 지운다. 지우지 못했으면 오류를 던진다.
    func execute(id: ShouldIBuyComment.ID, shouldIBuyID: ShouldIBuy.ID) async throws
}

// MARK: - DeleteCommentUseCaseImpl

/// 저장소에서 댓글을 지우는 구현.
public struct DeleteCommentUseCaseImpl {

    /// 댓글 저장소.
    private let repository: any ShouldIBuyCommentRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyCommentRepository) {
        self.repository = repository
    }
}

// MARK: - DeleteCommentUseCase

extension DeleteCommentUseCaseImpl: DeleteCommentUseCase {

    /// 저장소에서 댓글을 지운다.
    public func execute(id: ShouldIBuyComment.ID, shouldIBuyID: ShouldIBuy.ID) async throws {
        try await self.repository.deleteComment(id: id, shouldIBuyID: shouldIBuyID)
    }
}
