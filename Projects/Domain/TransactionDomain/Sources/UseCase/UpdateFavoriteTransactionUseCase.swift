// MARK: - UpdateFavoriteTransactionUseCase

/// 즐겨찾기의 카테고리, 내용, 금액을 고친다.
public protocol UpdateFavoriteTransactionUseCase: Sendable {

    /// 같은 `id`의 즐겨찾기를 `favorite`으로 바꾼다.
    func execute(_ favorite: FavoriteTransaction) async throws
}

// MARK: - UpdateFavoriteTransactionUseCaseImpl

/// Repository의 즐겨찾기를 고치는 구현.
public struct UpdateFavoriteTransactionUseCaseImpl {

    /// 즐겨찾기를 고칠 곳.
    private let favoriteRepository: any FavoriteTransactionRepository

    /// 구현을 만든다.
    public init(favoriteRepository: any FavoriteTransactionRepository) {
        self.favoriteRepository = favoriteRepository
    }
}

// MARK: - UpdateFavoriteTransactionUseCase

extension UpdateFavoriteTransactionUseCaseImpl: UpdateFavoriteTransactionUseCase {

    public func execute(_ favorite: FavoriteTransaction) async throws {
        try await self.favoriteRepository.update(favorite)
    }
}
