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

    /// 살까말까를 지우고, 목록을 다시 받아 온다.
    public func execute(id: ShouldIBuy.ID) async throws {
        try await self.repository.delete(id: id)
        // TODO: 서버 도입 후 받아 오기 실패를 따로 처리하기. 지금은 삭제는 됐는데 받아 오기만 실패해도 오류를 던진다.
        try await self.repository.loadSummaries()
    }
}
