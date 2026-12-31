import ShouldIBuyDomain

// MARK: - FirstFailurePostCommentUseCase

/// 느린 연결에서 첫 댓글 전송만 실패하는 가짜 UseCase.
actor FirstFailurePostCommentUseCase {

    /// 두 번째부터 댓글을 실제로 올리는 UseCase.
    private let base: any PostCommentUseCase

    /// 이미 한 번 실패했는지.
    private var didFail = false

    /// 댓글을 올릴 UseCase를 받아 만든다.
    init(base: any PostCommentUseCase) {
        self.base = base
    }
}

// MARK: - PostCommentUseCase

extension FirstFailurePostCommentUseCase: PostCommentUseCase {

    /// 1초 기다린 뒤, 처음이면 오류를 던지고 그다음부터는 댓글을 올린다.
    func execute(
        shouldIBuyID: ShouldIBuy.ID,
        text: String,
        visibility: ShouldIBuyComment.Visibility
    ) async throws -> ShouldIBuyComment {
        try await Task.sleep(for: .seconds(1))
        guard self.didFail else {
            self.didFail = true
            throw FirstFailurePostCommentUseCaseError.offline
        }

        return try await self.base.execute(shouldIBuyID: shouldIBuyID, text: text, visibility: visibility)
    }
}

// MARK: - FirstFailurePostCommentUseCaseError

/// 데모에서 일부러 던지는 오류.
enum FirstFailurePostCommentUseCaseError: Error {

    /// 인터넷에 연결되지 않았다.
    case offline
}
