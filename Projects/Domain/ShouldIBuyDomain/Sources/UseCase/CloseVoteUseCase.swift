import Foundation

// MARK: - CloseVoteUseCase

/// 작성자가 결정을 남기며 투표를 마감하는 규약.
public protocol CloseVoteUseCase: Sendable {

    /// 샀는지, 무엇을 샀는지와 한마디를 남기며 투표를 지금 마감한다.
    func execute(id: ShouldIBuy.ID, decision: Vote.Decision) async throws
}

// MARK: - CloseVoteUseCaseImpl

/// 저장소에 결정과 함께 투표 마감을 보내는 구현.
public struct CloseVoteUseCaseImpl {

    /// 살까말까 저장소.
    private let repository: any ShouldIBuyRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyRepository) {
        self.repository = repository
    }
}

// MARK: - CloseVoteUseCase

extension CloseVoteUseCaseImpl: CloseVoteUseCase {

    /// 결정을 남기며 투표를 지금 마감한다. 바뀐 살까말까는 구독으로 받는다.
    public func execute(id: ShouldIBuy.ID, decision: Vote.Decision) async throws {
        try await self.repository.closeVote(id: id, decision: decision)
    }
}
