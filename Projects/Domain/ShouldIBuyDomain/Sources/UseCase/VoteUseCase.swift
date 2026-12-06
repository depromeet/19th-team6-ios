import Foundation

// MARK: - VoteUseCase

/// 투표 버튼을 눌렀을 때의 투표 정책. 투표 버튼을 쓰는 모든 화면이 이 정책을 쓴다.
public protocol VoteUseCase: Sendable {

    /// 누른 선택지를 투표, 취소, 바꿔 투표 중 하나로 반영한다.
    /// - Parameters:
    ///   - postID: 투표할 글의 식별자.
    ///   - choice: 누른 선택지.
    ///   - currentChoice: 누른 순간 화면이 가진 최신 내 투표. 투표 전이면 `nil`.
    /// 결과는 돌려주지 않는다. 글 구독으로 받는다.
    func execute(postID: ShouldIBuyPost.ID, choice: VoteStatus.Choice, currentChoice: VoteStatus.Choice?) async throws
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
    ) async throws {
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
