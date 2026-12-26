import Foundation

import Network

// MARK: - CategoryAPI

/// 카테고리 API의 명세서 모음.
enum CategoryAPI {

    /// 지출과 수입 카테고리 전체. `GET /api/v1/categories`.
    static var fetchCategories: Endpoint<CategoryListResponse> {
        Endpoint(path: "/api/v1/categories")
    }
}
