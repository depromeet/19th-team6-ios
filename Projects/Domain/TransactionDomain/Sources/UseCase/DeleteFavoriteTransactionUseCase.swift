// MARK: - DeleteFavoriteTransactionUseCase

/// 즐겨찾기를 지운다.
public protocol DeleteFavoriteTransactionUseCase: Sendable {

    /// `id`의 즐겨찾기를 지운다. 이 즐겨찾기로 적은 내역은 그대로 남는다.
    func execute(id: FavoriteTransaction.ID) async throws
}

// MARK: - DeleteFavoriteTransactionUseCaseImpl

/// Repository에서 즐겨찾기를 지우는 구현.
public struct DeleteFavoriteTransactionUseCaseImpl {

    /// 즐겨찾기를 지울 곳.
    private let favoriteRepository: any FavoriteTransactionRepository

    /// 구현을 만든다.
    public init(favoriteRepository: any FavoriteTransactionRepository) {
        self.favoriteRepository = favoriteRepository
    }
}

// MARK: - DeleteFavoriteTransactionUseCase

extension DeleteFavoriteTransactionUseCaseImpl: DeleteFavoriteTransactionUseCase {

    public func execute(id: FavoriteTransaction.ID) async throws {
        try await self.favoriteRepository.delete(id: id)
    }
}
