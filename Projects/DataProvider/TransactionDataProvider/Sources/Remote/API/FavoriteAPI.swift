import Foundation

import Network

// MARK: - FavoriteAPI

/// 즐겨찾기 API의 명세서 모음.
enum FavoriteAPI {

    /// 즐겨찾기 전체. `GET /api/v1/favorites`.
    static var fetchFavorites: Endpoint<FavoriteListResponse> {
        Endpoint(path: "/api/v1/favorites")
    }

    /// 즐겨찾기 추가. `POST /api/v1/favorites`.
    static func addFavorite(_ request: FavoriteRequest) -> Endpoint<FavoriteResponse> {
        Endpoint(path: "/api/v1/favorites", method: .post, body: request)
    }

    /// 즐겨찾기의 카테고리, 내용, 금액 바꾸기. 예: `PATCH /api/v1/favorites/3`.
    static func updateFavorite(id: Int64, _ request: FavoriteRequest) -> Endpoint<FavoriteResponse> {
        Endpoint(path: "/api/v1/favorites/\(id)", method: .patch, body: request)
    }

    /// 즐겨찾기 지우기. 예: `DELETE /api/v1/favorites/3`.
    static func deleteFavorite(id: Int64) -> Endpoint<EmptyResponse> {
        Endpoint(path: "/api/v1/favorites/\(id)", method: .delete)
    }
}
