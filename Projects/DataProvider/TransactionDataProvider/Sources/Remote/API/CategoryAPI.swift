import Foundation

import Network

// MARK: - CategoryAPI

/// 카테고리 API의 명세서 모음.
enum CategoryAPI {

    /// 지출과 수입 카테고리 전체. `GET /api/v1/categories`.
    static var fetchCategories: Endpoint<CategoryListResponse> {
        Endpoint(path: "/api/v1/categories")
    }

    /// 카테고리 추가. `POST /api/v1/categories`.
    static func addCategory(_ request: CategoryCreateRequest) -> Endpoint<CategoryResponse> {
        Endpoint(path: "/api/v1/categories", method: .post, body: request)
    }

    /// 추가한 카테고리의 이름과 아이콘 바꾸기. 예: `PATCH /api/v1/categories/14`.
    static func updateCategory(id: Int64, _ request: CategoryUpdateRequest) -> Endpoint<CategoryResponse> {
        Endpoint(path: "/api/v1/categories/\(id)", method: .patch, body: request)
    }

    /// 추가한 카테고리 지우기. 예: `DELETE /api/v1/categories/14`.
    static func deleteCategory(id: Int64) -> Endpoint<EmptyResponse> {
        Endpoint(path: "/api/v1/categories/\(id)", method: .delete)
    }
}
