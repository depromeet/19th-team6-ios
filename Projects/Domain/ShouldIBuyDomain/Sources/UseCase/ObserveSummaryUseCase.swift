import Combine
import Foundation

// MARK: - ObserveSummaryUseCase

/// 살까말까 하나를 구독하는 규약.
public protocol ObserveSummaryUseCase: Sendable {

    /// 살까말까 하나를 구독한다. 목록에 없으면 `nil`을 받는다.
    func execute(id: ShouldIBuy.ID) -> AnyPublisher<ShouldIBuySummary?, Never>
}

// MARK: - ObserveSummaryUseCaseImpl

/// 저장소의 살까말까 하나를 구독하게 하는 구현.
public struct ObserveSummaryUseCaseImpl {

    /// 살까말까 저장소.
    private let repository: any ShouldIBuyRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyRepository) {
        self.repository = repository
    }
}

// MARK: - ObserveSummaryUseCase

extension ObserveSummaryUseCaseImpl: ObserveSummaryUseCase {

    /// 저장소의 살까말까 하나를 구독한다.
    public func execute(id: ShouldIBuy.ID) -> AnyPublisher<ShouldIBuySummary?, Never> {
        self.repository.summaryPublisher(id: id)
    }
}
