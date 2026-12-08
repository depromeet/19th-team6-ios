import Foundation

// MARK: - RegisterShouldIBuyPollUseCase

/// 구매 고민 투표를 등록하는 유즈케이스입니다.
public protocol RegisterShouldIBuyPollUseCase: Sendable {

    /// 등록 요청을 검증하고 확정한 투표를 저장합니다.
    func execute(_ pollRegistrationRequest: ShouldIBuyPollRegistrationRequest) async throws
}

// MARK: - RegisterShouldIBuyPollUseCaseImpl

/// 유효한 투표를 확정하고 저장소에 전달합니다.
public struct RegisterShouldIBuyPollUseCaseImpl {

    /// 등록한 투표를 보관하는 저장소입니다.
    private let shouldIBuyPollRepository: any ShouldIBuyPollRepository

    /// 등록 시각을 얻는 함수입니다.
    private let now: @Sendable () -> Date

    /// 등록한 투표를 저장할 구현과 등록 시각을 얻는 함수를 받습니다.
    public init(
        shouldIBuyPollRepository: any ShouldIBuyPollRepository,
        now: @escaping @Sendable () -> Date = { .now }
    ) {
        self.shouldIBuyPollRepository = shouldIBuyPollRepository
        self.now = now
    }
}

// MARK: - RegisterShouldIBuyPollUseCase

extension RegisterShouldIBuyPollUseCaseImpl: RegisterShouldIBuyPollUseCase {

    /// 현재 시각에 등록할 투표를 확정해 저장합니다.
    public func execute(_ pollRegistrationRequest: ShouldIBuyPollRegistrationRequest) async throws {
        let shouldIBuyPoll = try ShouldIBuyPoll(
            pollTitle: pollRegistrationRequest.pollTitle,
            pollDescription: pollRegistrationRequest.pollDescription,
            pollProducts: pollRegistrationRequest.pollProducts,
            registeredAt: self.now(),
            votingPeriodInSeconds: pollRegistrationRequest.votingPeriodInSeconds,
            pollAudiences: pollRegistrationRequest.pollAudiences
        )
        try await self.shouldIBuyPollRepository.save(shouldIBuyPoll)
    }
}
