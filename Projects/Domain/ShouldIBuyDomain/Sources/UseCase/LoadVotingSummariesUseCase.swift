import Foundation

// MARK: - LoadVotingSummariesUseCase

/// 투표 중인 살까말까 목록을 받아 오게 하는 규약.
public protocol LoadVotingSummariesUseCase: Sendable {

    /// 이 범위의 투표 중인 살까말까 목록을 받아 온다. 결과는 구독으로 받는다.
    func execute(scope: ShouldIBuyScope) async throws
}

// MARK: - LoadVotingSummariesUseCaseImpl

/// 저장소에 살까말까 목록을 받아 오게 하는 구현.
public struct LoadVotingSummariesUseCaseImpl {

    /// 살까말까 저장소.
    private let repository: any ShouldIBuyRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyRepository) {
        self.repository = repository
    }
}

// MARK: - LoadVotingSummariesUseCase

extension LoadVotingSummariesUseCaseImpl: LoadVotingSummariesUseCase {

    /// 저장소에 이 범위의 살까말까 목록을 받아 오게 한다.
    public func execute(scope: ShouldIBuyScope) async throws {
        try await self.repository.loadSummaries(scope: scope)
    }
}
