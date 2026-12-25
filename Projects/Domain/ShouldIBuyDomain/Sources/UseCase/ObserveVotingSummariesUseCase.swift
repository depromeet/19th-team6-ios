import Combine
import Foundation

// MARK: - ObserveVotingSummariesUseCase

/// 투표 중인 살까말까 목록을 구독하는 규약.
public protocol ObserveVotingSummariesUseCase: Sendable {

    /// 이 범위의 투표 중인 살까말까 목록을 구독한다.
    func execute(scope: ShouldIBuyScope) -> AnyPublisher<[ShouldIBuySummary], Never>
}

// MARK: - ObserveVotingSummariesUseCaseImpl

/// 저장소의 살까말까 목록을 구독하게 하는 구현.
public struct ObserveVotingSummariesUseCaseImpl {

    /// 살까말까 저장소.
    private let repository: any ShouldIBuyRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyRepository) {
        self.repository = repository
    }
}

// MARK: - ObserveVotingSummariesUseCase

extension ObserveVotingSummariesUseCaseImpl: ObserveVotingSummariesUseCase {

    /// 저장소에서 이 범위의 살까말까 목록을 구독한다.
    public func execute(scope: ShouldIBuyScope) -> AnyPublisher<[ShouldIBuySummary], Never> {
        self.repository.summariesPublisher(scope: scope)
    }
}
