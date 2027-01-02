import Foundation

import Network
import TransactionDomain

// MARK: - RemoteFavoriteTransactionRepository

/// 서버 API로 즐겨찾기를 가져오고 저장하는 구현.
public struct RemoteFavoriteTransactionRepository: Sendable {

    /// 서버에 수정 API가 없어 즐겨찾기를 고칠 수 없다는 에러.
    private struct UpdateUnavailableError: Error {}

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
        let endpoint = FavoriteAPI.addFavorite(FavoriteCreateRequest(favorite))
        let _: FavoriteResponse = try await self.client.send(endpoint)
    }

    public func update(_: FavoriteTransaction) async throws {
        // TODO: 서버에 즐겨찾기 수정 API가 생기면 연결하기
        throw UpdateUnavailableError()
    }

    public func delete(id: FavoriteTransaction.ID) async throws {
        let _: EmptyResponse = try await self.client.send(FavoriteAPI.deleteFavorite(id: id))
    }
}
