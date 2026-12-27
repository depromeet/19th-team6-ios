import Foundation

// MARK: - DeleteShouldIBuyUseCase

/// 작성자가 살까말까를 지우는 규약.
public protocol DeleteShouldIBuyUseCase: Sendable {

    /// 살까말까를 지운다.
    func execute(id: ShouldIBuy.ID) async throws
}

// MARK: - DeleteShouldIBuyUseCaseImpl

/// 저장소에 삭제를 보내는 구현.
public struct DeleteShouldIBuyUseCaseImpl {

    /// 살까말까 저장소.
    private let repository: any ShouldIBuyRepository

    /// 저장소를 받아 만든다.
    public init(repository: any ShouldIBuyRepository) {
        self.repository = repository
    }
}

// MARK: - DeleteShouldIBuyUseCase

extension DeleteShouldIBuyUseCaseImpl: DeleteShouldIBuyUseCase {

    /// 살까말까를 지운다. 바뀐 목록은 구독으로 받는다.
    public func execute(id: ShouldIBuy.ID) async throws {
        try await self.repository.delete(id: id)
    }
}
