import Foundation

// MARK: - RefreshVotingSummariesUseCase

/// 투표 중인 살까말까 목록을 다시 받아 오게 하는 규약.
public protocol RefreshVotingSummariesUseCase: Sendable {

    /// 투표 중인 살까말까 목록을 다시 받아 온다. 결과는 구독으로 받는다.
    func execute() async throws
}

// MARK: - RefreshVotingSummariesUseCaseImpl

/// 저장소에 살까말까 목록을 다시 받아 오게 하는 구현.
public struct RefreshVotingSummariesUseCaseImpl {

    /// 살까말까 저장소.
    private let repository: any ShouldIBuyRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyRepository) {
        self.repository = repository
    }
}

// MARK: - RefreshVotingSummariesUseCase

extension RefreshVotingSummariesUseCaseImpl: RefreshVotingSummariesUseCase {

    /// 저장소에 살까말까 목록을 다시 받아 오게 한다.
    public func execute() async throws {
        try await self.repository.refreshSummaries()
    }
}
