import Foundation

// MARK: - VoteUseCase

/// 투표 버튼을 눌렀을 때의 투표 정책. 투표 버튼을 쓰는 모든 화면이 이 정책을 쓴다.
public protocol VoteUseCase: Sendable {

    /// 누른 선택지와 지금 내 투표를 보고 투표, 취소, 반대 투표 중 하나를 한다.
    /// - 투표하지 않았으면 고른 쪽에 투표한다.
    /// - 고른 쪽을 다시 누르면 투표를 취소한다.
    /// - 다른 쪽을 누르면 반대 투표로 바로 바꾼다.
    /// - Parameters:
    ///   - postID: 투표할 글의 식별자.
    ///   - choice: 누른 선택지.
    ///   - currentChoice: 누른 순간 화면이 가진 최신 내 투표. 투표 전이면 `nil`.
    /// - Returns: 반영된 득표 정보.
    func execute(postID: String, choice: VoteTally.Choice, currentChoice: VoteTally.Choice?) async throws -> VoteTally
}

// MARK: - VoteUseCaseImpl

/// 저장소에 투표나 취소를 보내는 구현.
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

    /// 고른 쪽을 다시 누르면 취소하고, 그 밖에는 고른 쪽에 투표한다(반대 투표 포함).
    public func execute(
        postID: String,
        choice: VoteTally.Choice,
        currentChoice: VoteTally.Choice?
    ) async throws -> VoteTally {
        if currentChoice == choice {
            return try await self.repository.cancelVote(postID: postID)
        }
        return try await self.repository.vote(postID: postID, choice: choice)
    }
}
