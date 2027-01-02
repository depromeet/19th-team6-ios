import Combine

import ShouldIBuyDomain

// MARK: - EndlessLoadingUseCase

/// 로딩 화면을 계속 볼 수 있게, 목록, 글, 댓글을 끝내 주지 않는 가짜 UseCase.
struct EndlessLoadingUseCase {}

// MARK: - ObserveVotingSummariesUseCase

extension EndlessLoadingUseCase: ObserveVotingSummariesUseCase {

    /// 아무것도 내보내지 않는다.
    func execute() -> AnyPublisher<[ShouldIBuySummary], Never> {
        Empty(completeImmediately: false).eraseToAnyPublisher()
    }
}

// MARK: - LoadVotingSummariesUseCase

extension EndlessLoadingUseCase: LoadVotingSummariesUseCase {

    /// 취소될 때까지 끝나지 않는다.
    func execute() async throws {
        try await Task.sleep(for: .seconds(86400))
    }
}

// MARK: - ObserveSummaryUseCase

extension EndlessLoadingUseCase: ObserveSummaryUseCase {

    /// 아무것도 내보내지 않는다.
    func execute(id _: ShouldIBuy.ID) -> AnyPublisher<ShouldIBuySummary, Never> {
        Empty(completeImmediately: false).eraseToAnyPublisher()
    }
}

// MARK: - LoadSummaryUseCase

extension EndlessLoadingUseCase: LoadSummaryUseCase {

    /// 취소될 때까지 끝나지 않는다.
    func execute(id _: ShouldIBuy.ID) async throws {
        try await Task.sleep(for: .seconds(86400))
    }
}

// MARK: - FetchCommentsUseCase

extension EndlessLoadingUseCase: FetchCommentsUseCase {

    /// 취소될 때까지 끝나지 않는다.
    func execute(shouldIBuyID _: ShouldIBuy.ID) async throws -> [ShouldIBuyComment] {
        try await Task.sleep(for: .seconds(86400))
        return []
    }
}
