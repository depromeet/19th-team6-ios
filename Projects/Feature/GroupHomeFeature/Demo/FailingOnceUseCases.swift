import Combine
import Foundation

import ShouldIBuyDomain

// MARK: - FailingOnce

/// 처음 한 번만 실패하고 그 뒤로는 성공하게 하는 스위치. 로딩 중, 로딩 실패 안내, 새로고침을 확인할 때 쓴다.
/// 로딩 중이 보이도록 부를 때마다 2초를 기다린다.
actor FailingOnce {

    /// 이미 한 번 실패했는지.
    private var didFail = false

    /// 2초 뒤에 끝난다. 처음 부르면 연결 오류를 던진다.
    func check() async throws {
        let shouldFail = !self.didFail
        self.didFail = true
        try await Task.sleep(for: .seconds(2))

        guard shouldFail else { return }

        throw URLError(.notConnectedToInternet)
    }
}

// MARK: - FailingOnceVotingSummaries

/// 처음 한 번 실패하는 목록 조회와, 조회에 성공한 뒤에만 목록을 내보내는 구독의 짝.
/// 메모리 저장소는 구독하자마자 목록을 내보내서, 그대로 쓰면 실패해도 목록이 보인다.
struct FailingOnceVotingSummaries: LoadVotingSummariesUseCase, @unchecked Sendable {

    /// 처음 한 번 실패시키는 스위치.
    let failure = FailingOnce()

    /// 조회에 성공했는지.
    let didLoad = CurrentValueSubject<Bool, Never>(false)

    /// 처음에는 실패하고, 다시 부르면 성공한다.
    func execute() async throws {
        try await self.failure.check()
        self.didLoad.send(true)
    }

    /// 조회에 성공한 뒤에만 목록을 내보내는 구독.
    func observing(_ base: any ObserveVotingSummariesUseCase) -> any ObserveVotingSummariesUseCase {
        ObserveAfterLoad(base: base, didLoad: self.didLoad)
    }

    /// 조회에 성공하기 전에는 목록을 막아 두는 구독.
    private struct ObserveAfterLoad: ObserveVotingSummariesUseCase, @unchecked Sendable {

        /// 실제 목록 구독.
        let base: any ObserveVotingSummariesUseCase

        /// 조회에 성공했는지.
        let didLoad: CurrentValueSubject<Bool, Never>

        /// 조회에 성공한 뒤부터 실제 목록을 내보낸다.
        func execute() -> AnyPublisher<[ShouldIBuySummary], Never> {
            self.base.execute()
                .combineLatest(self.didLoad.filter(\.self))
                .map(\.0)
                .eraseToAnyPublisher()
        }
    }
}

// MARK: - FailingOnceFetchCommentsUseCase

/// 처음 한 번 실패하는 댓글 조회.
struct FailingOnceFetchCommentsUseCase: FetchCommentsUseCase {

    /// 처음 한 번 실패시키는 스위치.
    let failure = FailingOnce()

    /// 실제 댓글 조회.
    let base: any FetchCommentsUseCase

    /// 처음에는 실패하고, 다시 부르면 댓글을 가져온다.
    func execute(shouldIBuyID: ShouldIBuy.ID) async throws -> [ShouldIBuyComment] {
        try await self.failure.check()
        return try await self.base.execute(shouldIBuyID: shouldIBuyID)
    }
}
