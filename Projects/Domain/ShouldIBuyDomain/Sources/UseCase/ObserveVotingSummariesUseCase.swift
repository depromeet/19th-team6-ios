import Combine
import Foundation

// MARK: - ObserveVotingSummariesUseCase

/// 투표 중인 살까말까 목록을 구독하는 규약.
public protocol ObserveVotingSummariesUseCase: Sendable {

    /// 투표 중인 살까말까 목록을 구독한다. 목록을 받기 전에는 아무것도 오지 않는다. 응답을 기다리는 내 투표도 반영되어 온다.
    func execute() -> AnyPublisher<[ShouldIBuySummary], Never>
}

// MARK: - ObserveVotingSummariesUseCaseImpl

/// 저장소의 살까말까 목록을 구독하게 하는 구현.
public struct ObserveVotingSummariesUseCaseImpl {

    /// 살까말까 저장소.
    private let repository: any ShouldIBuyRepository

    /// 요청 중인 글마다 마지막으로 누른 투표.
    private let pendingVotes: PendingVoteStore

    /// 저장소와, `VoteUseCase`와 같이 쓰는 `PendingVoteStore`를 받아 만든다.
    public init(repository: any ShouldIBuyRepository, pendingVotes: PendingVoteStore) {
        self.repository = repository
        self.pendingVotes = pendingVotes
    }
}

// MARK: - ObserveVotingSummariesUseCase

extension ObserveVotingSummariesUseCaseImpl: ObserveVotingSummariesUseCase {

    /// 저장소의 목록에 응답을 기다리는 투표를 얹어 내보낸다.
    public func execute() -> AnyPublisher<[ShouldIBuySummary], Never> {
        self.pendingVotes.applyingVotes(to: self.repository.summariesPublisher())
    }
}
