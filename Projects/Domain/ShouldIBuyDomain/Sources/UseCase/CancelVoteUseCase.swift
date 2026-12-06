import Foundation

// MARK: - CancelVoteUseCase

/// 살까말까 글에 한 내 투표를 취소하는 규약.
public protocol CancelVoteUseCase: Sendable {

    /// 글 하나에 한 내 투표를 취소한다.
    /// - Returns: 취소가 반영된 득표 정보.
    func execute(postID: String) async throws -> VoteTally
}

// MARK: - CancelVoteUseCaseImpl

/// 저장소에 투표 취소를 보내는 구현.
public struct CancelVoteUseCaseImpl {

    /// 살까말까 글 저장소.
    private let repository: any ShouldIBuyPostRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyPostRepository) {
        self.repository = repository
    }
}

// MARK: - CancelVoteUseCase

extension CancelVoteUseCaseImpl: CancelVoteUseCase {

    /// 저장소에 취소를 보내고 반영된 득표 정보를 돌려준다.
    public func execute(postID: String) async throws -> VoteTally {
        try await self.repository.cancelVote(postID: postID)
    }
}
