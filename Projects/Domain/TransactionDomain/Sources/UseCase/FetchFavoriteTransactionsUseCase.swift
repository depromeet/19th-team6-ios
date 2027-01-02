// MARK: - FetchFavoriteTransactionsUseCase

/// 저장해 둔 즐겨찾기를 가져온다.
public protocol FetchFavoriteTransactionsUseCase: Sendable {

    /// 즐겨찾기를 모두 가져온다. 지출용과 수입용이 섞여 있다.
    func execute() async throws -> [FavoriteTransaction]
}

// MARK: - FetchFavoriteTransactionsUseCaseImpl

/// Repository에서 즐겨찾기를 가져오는 구현.
public struct FetchFavoriteTransactionsUseCaseImpl {

    /// 즐겨찾기를 가져올 곳.
    private let favoriteRepository: any FavoriteTransactionRepository

    /// 구현을 만든다.
    public init(favoriteRepository: any FavoriteTransactionRepository) {
        self.favoriteRepository = favoriteRepository
    }
}

// MARK: - FetchFavoriteTransactionsUseCase

extension FetchFavoriteTransactionsUseCaseImpl: FetchFavoriteTransactionsUseCase {

    public func execute() async throws -> [FavoriteTransaction] {
        try await self.favoriteRepository.fetchFavorites()
    }
}
