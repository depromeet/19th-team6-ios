import Foundation

// MARK: - CreateShouldIBuyUseCase

/// 단일 상품 또는 비교 투표를 등록한다.
public protocol CreateShouldIBuyUseCase: Sendable {

    /// 작성한 투표를 저장한다.
    func execute(_ submission: VoteSubmission) async throws
}

// MARK: - CreateShouldIBuyUseCaseImpl

/// 그룹 홈과 저장소를 공유한다.
public struct CreateShouldIBuyUseCaseImpl {

    /// 등록한 글과 기존 글의 투표 상태를 보관한다.
    private let repository: any VoteCreationRepository

    /// 앱에서 사용하는 글 저장소를 받는다.
    public init(repository: any VoteCreationRepository) {
        self.repository = repository
    }
}

// MARK: - CreateShouldIBuyUseCase

extension CreateShouldIBuyUseCaseImpl: CreateShouldIBuyUseCase {

    /// 작성자가 확정한 투표를 저장한다.
    public func execute(_ submission: VoteSubmission) async throws {
        try await self.repository.create(submission)
    }
}
