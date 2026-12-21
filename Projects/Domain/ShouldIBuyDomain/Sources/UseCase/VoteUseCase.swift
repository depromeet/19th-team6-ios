import Foundation

// MARK: - VoteUseCase

/// 투표 버튼을 눌렀을 때의 투표 정책. 투표 버튼을 쓰는 모든 화면이 이 정책을 쓴다.
public protocol VoteUseCase: Sendable {

    /// 누른 선택지를 투표, 취소, 바꿔 투표 중 하나로 반영한다.
    /// - Parameters:
    ///   - id: 투표할 글의 식별자.
    ///   - choice: 누른 선택지.
    ///   - currentChoice: 누른 순간 화면이 가진 최신 내 투표. 투표 전이면 `nil`.
    /// 결과는 돌려주지 않는다. 구독으로 받는다.
    func execute(id: ShouldIBuy.ID, choice: Vote.Choice, currentChoice: Vote.Choice?) async throws
}

// MARK: - VoteUseCaseImpl

/// 저장소에 투표, 바꾸기, 취소를 보내는 구현.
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

    /// 투표 전이면 투표, 같은 쪽이면 취소, 다른 쪽이면 투표 바꾸기를 하고, 바뀐 살까말까를 다시 받아 온다.
    public func execute(
        id: ShouldIBuy.ID,
        choice: Vote.Choice,
        currentChoice: Vote.Choice?
    ) async throws {
        switch currentChoice {
        case nil:
            try await self.repository.vote(id: id, choice: choice)
        case .some(choice):
            try await self.repository.cancelVote(id: id, choice: choice)
        case .some:
            try await self.repository.changeVote(id: id, choice: choice)
        }
        // TODO: 서버 도입 후 다시 받기 실패를 따로 처리하기. 지금은 투표는 됐는데 다시 받기만 실패해도 오류를 던져, 된 투표가 실패로 보인다.
        try await self.repository.refreshSummary(id: id)
    }
}
