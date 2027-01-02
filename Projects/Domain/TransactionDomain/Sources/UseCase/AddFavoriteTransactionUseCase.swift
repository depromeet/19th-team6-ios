// MARK: - AddFavoriteTransactionUseCase

/// 즐겨찾기를 추가한다.
public protocol AddFavoriteTransactionUseCase: Sendable {

    /// `favorite`을 저장한다. 추가한 즐겨찾기는 목록을 다시 가져오면 들어 있다.
    func execute(_ favorite: FavoriteTransactionSubmission) async throws
}

// MARK: - AddFavoriteTransactionUseCaseImpl

/// Repository에 즐겨찾기를 추가하는 구현.
public struct AddFavoriteTransactionUseCaseImpl {

    /// 즐겨찾기를 추가할 곳.
    private let favoriteRepository: any FavoriteTransactionRepository

    /// 구현을 만든다.
    public init(favoriteRepository: any FavoriteTransactionRepository) {
        self.favoriteRepository = favoriteRepository
    }
}

// MARK: - AddFavoriteTransactionUseCase

extension AddFavoriteTransactionUseCaseImpl: AddFavoriteTransactionUseCase {

    public func execute(_ favorite: FavoriteTransactionSubmission) async throws {
        try await self.favoriteRepository.add(favorite)
    }
}
