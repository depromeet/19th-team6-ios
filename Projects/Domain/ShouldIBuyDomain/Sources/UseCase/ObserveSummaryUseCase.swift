import Combine
import Foundation

// MARK: - ObserveSummaryUseCase

/// 살까말까 하나를 구독하는 규약.
public protocol ObserveSummaryUseCase: Sendable {

    /// 살까말까 하나를 구독한다. 응답을 기다리는 내 투표도 반영되어 온다.
    func execute(id: ShouldIBuy.ID) -> AnyPublisher<ShouldIBuySummary, Never>
}

// MARK: - ObserveSummaryUseCaseImpl

/// 저장소의 살까말까 하나를 구독하게 하는 구현.
public struct ObserveSummaryUseCaseImpl {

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

// MARK: - ObserveSummaryUseCase

extension ObserveSummaryUseCaseImpl: ObserveSummaryUseCase {

    /// 저장소의 살까말까에 응답을 기다리는 투표를 얹어 내보낸다. 목록 구독과 달리 마감한 글도 온다.
    public func execute(id: ShouldIBuy.ID) -> AnyPublisher<ShouldIBuySummary, Never> {
        // `applyingVotes`가 목록을 받으므로, 글 하나를 배열에 담아 넘기고 다시 꺼낸다.
        let summaries = self.repository.summaryPublisher(id: id).map { [$0] }.eraseToAnyPublisher()

        return self.pendingVotes
            .applyingVotes(to: summaries)
            .compactMap(\.first)
            .eraseToAnyPublisher()
    }
}
