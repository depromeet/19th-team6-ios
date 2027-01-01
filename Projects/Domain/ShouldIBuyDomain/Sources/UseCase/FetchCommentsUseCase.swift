import Foundation

// MARK: - FetchCommentsUseCase

/// 살까말까의 댓글을 가져오는 규약.
public protocol FetchCommentsUseCase: Sendable {

    /// 살까말까에 달린 댓글을 오래된 순으로 가져온다.
    func execute(shouldIBuyID: ShouldIBuy.ID) async throws -> [ShouldIBuyComment]
}

// MARK: - FetchCommentsUseCaseImpl

/// 저장소에서 댓글을 가져오는 구현.
public struct FetchCommentsUseCaseImpl {

    /// 댓글 저장소.
    private let repository: any ShouldIBuyCommentRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyCommentRepository) {
        self.repository = repository
    }
}

// MARK: - FetchCommentsUseCase

extension FetchCommentsUseCaseImpl: FetchCommentsUseCase {

    /// 저장소에서 댓글을 가져온다.
    public func execute(shouldIBuyID: ShouldIBuy.ID) async throws -> [ShouldIBuyComment] {
        try await self.repository.fetchComments(shouldIBuyID: shouldIBuyID)
    }
}
