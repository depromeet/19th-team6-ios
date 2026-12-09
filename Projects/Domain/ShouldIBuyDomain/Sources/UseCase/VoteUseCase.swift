import Foundation

// MARK: - VoteUseCase

/// 투표 버튼을 눌렀을 때의 투표 정책. 투표 버튼을 쓰는 모든 화면이 이 정책을 쓴다.
public protocol VoteUseCase: Sendable {

    /// 누른 선택지를 반영한 투표 현황을 돌려준다.
    /// - Parameters:
    ///   - postID: 투표할 글의 식별자.
    ///   - choice: 누른 선택지.
    ///   - currentChoice: 누른 순간 화면이 가진 최신 내 투표. 투표 전이면 `nil`.
    func execute(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice, currentChoice: VoteStatus.Choice?) async throws
        -> VoteStatus
}

// MARK: - VoteUseCaseImpl

/// 저장소에 투표, 바꾸기, 취소를 보내는 구현.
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

    /// 투표 전이면 투표, 같은 쪽이면 취소, 다른 쪽이면 투표 바꾸기를 한다.
    public func execute(
        postID: ShouldIBuyPost.ID,
        choice: VoteStatus.Choice,
        currentChoice: VoteStatus.Choice?
    ) async throws -> VoteStatus {
        switch currentChoice {
        case nil:
            try await self.repository.vote(postID: postID, choice: choice)
        case .some(choice):
            try await self.repository.cancelVote(postID: postID, choice: choice)
        case .some:
            try await self.repository.changeVote(postID: postID, choice: choice)
        }
    }
}

// MARK: - CloseVotingUseCase

/// 내 살까말까의 투표를 마감하는 규약.
public protocol CloseVotingUseCase: Sendable {

    /// 투표를 마감한다.
    func execute(postID: ShouldIBuyPost.ID) async throws
}

// MARK: - CloseVotingUseCaseImpl

/// 저장소에 투표 마감을 맡기는 구현.
public struct CloseVotingUseCaseImpl {

    /// 살까말까 글 저장소.
    private let repository: any ShouldIBuyPostRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyPostRepository) {
        self.repository = repository
    }
}

// MARK: - CloseVotingUseCase

extension CloseVotingUseCaseImpl: CloseVotingUseCase {

    /// 저장소에서 투표를 마감한다.
    public func execute(postID: ShouldIBuyPost.ID) async throws {
        try await self.repository.closeVoting(postID: postID)
    }
}
