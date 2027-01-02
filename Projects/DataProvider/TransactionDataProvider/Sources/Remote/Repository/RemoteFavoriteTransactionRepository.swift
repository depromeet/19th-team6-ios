import Foundation

import Network
import TransactionDomain

// MARK: - RemoteFavoriteTransactionRepository

/// 서버 API로 즐겨찾기를 가져오고 저장하는 구현.
public struct RemoteFavoriteTransactionRepository: Sendable {

    /// 서버에 요청을 보내는 통로. App이 만든 하나를 여러 Repository가 같이 쓴다.
    private let client: APIClient

    /// 구현을 만든다.
    public init(client: APIClient) {
        self.client = client
    }
}

// MARK: - FavoriteTransactionRepository

extension RemoteFavoriteTransactionRepository: FavoriteTransactionRepository {

    public func fetchFavorites() async throws -> [FavoriteTransaction] {
        let response: FavoriteListResponse = try await self.client.send(FavoriteAPI.fetchFavorites)

        return response.favorites.map { $0.toDomain() }
    }

    public func add(_ favorite: FavoriteTransactionSubmission) async throws {
        let request = FavoriteRequest(
            category: favorite.category,
            amount: favorite.amount,
            content: favorite.content
        )
        let endpoint = FavoriteAPI.addFavorite(request)
        // 서버가 저장한 즐겨찾기를 돌려주지만, 저장한 뒤 목록을 다시 불러오므로 쓰지 않는다.
        let _: FavoriteResponse = try await self.client.send(endpoint)
    }

    public func update(_ favorite: FavoriteTransaction) async throws {
        let request = FavoriteRequest(
            category: favorite.category,
            amount: favorite.amount,
            content: favorite.content
        )
        let endpoint = FavoriteAPI.updateFavorite(id: favorite.id, request)
        // 서버가 저장한 즐겨찾기를 돌려주지만, 저장한 뒤 목록을 다시 불러오므로 쓰지 않는다.
        let _: FavoriteResponse = try await self.client.send(endpoint)
    }

    public func delete(id: FavoriteTransaction.ID) async throws {
        let _: EmptyResponse = try await self.client.send(FavoriteAPI.deleteFavorite(id: id))
    }
}
