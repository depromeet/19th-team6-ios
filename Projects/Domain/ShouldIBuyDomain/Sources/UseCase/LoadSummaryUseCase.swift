import Foundation

// MARK: - LoadSummaryUseCase

/// 살까말까 하나를 받아 오게 하는 규약.
public protocol LoadSummaryUseCase: Sendable {

    /// 살까말까 하나를 받아 온다. 결과는 구독으로 받는다.
    func execute(id: ShouldIBuy.ID) async throws
}

// MARK: - LoadSummaryUseCaseImpl

/// 저장소에 살까말까 하나를 받아 오게 하는 구현.
public struct LoadSummaryUseCaseImpl {

    /// 살까말까 저장소.
    private let repository: any ShouldIBuyRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyRepository) {
        self.repository = repository
    }
}

// MARK: - LoadSummaryUseCase

extension LoadSummaryUseCaseImpl: LoadSummaryUseCase {

    /// 저장소에 살까말까 하나를 받아 오게 한다.
    public func execute(id: ShouldIBuy.ID) async throws {
        try await self.repository.loadSummary(id: id)
    }
}
