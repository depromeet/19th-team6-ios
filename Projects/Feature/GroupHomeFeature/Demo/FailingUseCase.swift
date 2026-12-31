import ShouldIBuyDomain

// MARK: - FailingUseCase

/// 에러 토스트를 볼 수 있게, 부르면 늘 실패하는 가짜 UseCase.
struct FailingUseCase {}

// MARK: - DemoFailure

/// 가짜 UseCase가 서버 대신 던지는 오류.
struct DemoFailure: Error {}

// MARK: - FailingUseCase + LoadSummaryUseCase

extension FailingUseCase: LoadSummaryUseCase {

    /// 늘 실패한다.
    func execute(id _: ShouldIBuy.ID) async throws {
        throw DemoFailure()
    }
}

// MARK: - FailingUseCase + DeleteShouldIBuyUseCase

/// `LoadSummaryUseCase`와 모양이 같아 그 구현을 같이 쓴다.
extension FailingUseCase: DeleteShouldIBuyUseCase {}

// MARK: - FailingUseCase + VoteUseCase

extension FailingUseCase: VoteUseCase {

    /// 늘 실패한다.
    func execute(id _: ShouldIBuy.ID, choice _: Vote.Choice, currentChoice _: Vote.Choice?) async throws {
        throw DemoFailure()
    }
}

// MARK: - FailingUseCase + CloseVoteUseCase

extension FailingUseCase: CloseVoteUseCase {

    /// 늘 실패한다.
    func execute(id _: ShouldIBuy.ID, decision _: Vote.Decision) async throws {
        throw DemoFailure()
    }
}

// MARK: - FailingUseCase + PostCommentUseCase

extension FailingUseCase: PostCommentUseCase {

    /// 전송 중인 모습이 보이게 1초 기다린 뒤 늘 실패한다.
    func execute(
        shouldIBuyID _: ShouldIBuy.ID,
        text _: String,
        visibility _: ShouldIBuyComment.Visibility
    ) async throws -> ShouldIBuyComment {
        try await Task.sleep(for: .seconds(1))
        throw DemoFailure()
    }
}

// MARK: - FailingUseCase + DeleteCommentUseCase

extension FailingUseCase: DeleteCommentUseCase {

    /// 늘 실패한다.
    func execute(id _: ShouldIBuyComment.ID, shouldIBuyID _: ShouldIBuy.ID) async throws {
        throw DemoFailure()
    }
}

// MARK: - FailingRefetchCommentsUseCase

/// 처음 한 번만 댓글을 주고, 다시 불러오면 실패하는 가짜 UseCase. 보던 댓글이 있을 때의 실패를 확인한다.
actor FailingRefetchCommentsUseCase {

    /// 처음에 댓글을 주는 UseCase.
    private let fetchCommentsUseCase: any FetchCommentsUseCase

    /// 댓글을 이미 줬는지.
    private var didFetch = false

    /// 처음에 댓글을 줄 UseCase를 받아 만든다.
    init(first fetchCommentsUseCase: any FetchCommentsUseCase) {
        self.fetchCommentsUseCase = fetchCommentsUseCase
    }
}

// MARK: - FetchCommentsUseCase

extension FailingRefetchCommentsUseCase: FetchCommentsUseCase {

    /// 처음이면 댓글을 주고, 그다음부터는 실패한다.
    func execute(shouldIBuyID: ShouldIBuy.ID) async throws -> [ShouldIBuyComment] {
        guard !self.didFetch else { throw DemoFailure() }

        self.didFetch = true
        return try await self.fetchCommentsUseCase.execute(shouldIBuyID: shouldIBuyID)
    }
}
