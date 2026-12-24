import Foundation

// MARK: - VoteUseCase

/// 투표 버튼을 눌렀을 때의 투표 정책 규약.
public protocol VoteUseCase: Sendable {

    /// 누른 선택지를 투표, 취소, 바꿔 투표 중 하나로 반영한다.
    /// - Parameters:
    ///   - id: 투표할 글의 식별자.
    ///   - choice: 누른 선택지.
    ///   - currentChoice: 투표하기 직전의 내 선택. 투표 전이면 `nil`.
    /// 결과는 돌려주지 않는다. 구독으로 받는다.
    func execute(id: ShouldIBuy.ID, choice: Vote.Choice, currentChoice: Vote.Choice?) async throws
}

// MARK: - VoteUseCaseImpl

/// 저장소에 투표와 취소를 보내는 구현.
public struct VoteUseCaseImpl {

    /// 살까말까 저장소.
    private let repository: any ShouldIBuyRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyRepository) {
        self.repository = repository
    }
}

// MARK: - VoteUseCase

extension VoteUseCaseImpl: VoteUseCase {

    /// 고른 쪽을 다시 누르면 취소하고, 투표 전이거나 다른 쪽이면 누른 쪽에 투표한다.
    public func execute(
        id: ShouldIBuy.ID,
        choice: Vote.Choice,
        currentChoice: Vote.Choice?
    ) async throws {
        switch currentChoice {
        case choice:
            try await self.repository.cancelVote(id: id)
        default:
            try await self.repository.vote(id: id, choice: choice)
        }
    }
}
