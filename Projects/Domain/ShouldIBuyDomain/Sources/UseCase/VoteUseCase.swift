import Foundation

// MARK: - VoteUseCase

/// 살까말까 글에 투표하는 규약.
public protocol VoteUseCase: Sendable {

    /// 글 하나의 선택지에 투표한다. 이미 다른 쪽에 투표했으면 고른 쪽으로 바꾼다.
    /// - Returns: 투표가 반영된 득표 정보.
    func execute(postID: String, choice: VoteTally.Choice) async throws -> VoteTally
}

// MARK: - VoteUseCaseImpl

/// 저장소에 투표를 보내는 구현.
public struct VoteUseCaseImpl {

    /// 살까말까 글 저장소.
    private let repository: any ShouldIBuyPostRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyPostRepository) {
        self.repository = repository
    }
}

// MARK: - VoteUseCase

extension VoteUseCaseImpl: VoteUseCase {

    /// 저장소에 투표를 보내고 반영된 득표 정보를 돌려준다.
    public func execute(postID: String, choice: VoteTally.Choice) async throws -> VoteTally {
        try await self.repository.vote(postID: postID, choice: choice)
    }
}
