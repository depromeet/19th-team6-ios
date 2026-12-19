import Foundation

// MARK: - CreateShouldIBuyUseCase

/// 단일 상품 투표를 등록한다.
public protocol CreateShouldIBuyUseCase: Sendable {

    /// 등록된 그룹 홈 카드를 돌려준다.
    func execute(_ submission: VoteSubmission) async throws -> ShouldIBuyPost
}

// MARK: - CreateShouldIBuyUseCaseImpl

/// 그룹 홈과 저장소를 공유한다.
public struct CreateShouldIBuyUseCaseImpl {

    /// 등록한 글과 기존 글의 투표 상태를 보관한다.
    private let repository: any ShouldIBuyPostRepository

    /// 앱에서 사용하는 글 저장소를 받는다.
    public init(repository: any ShouldIBuyPostRepository) {
        self.repository = repository
    }
}

// MARK: - CreateShouldIBuyUseCase

extension CreateShouldIBuyUseCaseImpl: CreateShouldIBuyUseCase {

    /// 작성자가 확정한 투표를 저장한다.
    public func execute(_ submission: VoteSubmission) async throws -> ShouldIBuyPost {
        try await self.repository.create(submission)
    }
}
