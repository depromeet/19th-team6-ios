import Foundation

import TransactionDomain

// MARK: - CategoryListResponse

/// `GET /api/v1/categories`의 `data`. 서버가 지출과 수입을 나눠서 준다.
struct CategoryListResponse: Decodable, Sendable {

    /// 지출 카테고리. 서버 정렬 순서이고 기타가 마지막이다.
    let expense: [CategoryResponse]

    /// 수입 카테고리. 서버 정렬 순서이고 기타가 마지막이다.
    let income: [CategoryResponse]
}

// MARK: - CategoryResponse

/// 서버가 주는 카테고리 하나. 쓰는 필드만 읽는다.
struct CategoryResponse: Decodable, Sendable {

    /// 서버가 발급한 카테고리 ID.
    let id: Int64

    /// 화면에 보이는 이름.
    let name: String

    /// 아이콘 키. 예: `"food"`.
    let iconKey: String

    /// 기본 카테고리인지. 사용자가 추가한 카테고리면 `false`다.
    let isDefault: Bool
}

// MARK: - 도메인 변환

extension CategoryResponse {

    /// 도메인 카테고리로 바꾼다. 지출인지 수입인지는 서버가 나눠 준 목록으로 정한다.
    func toDomain(type: TransactionType) -> TransactionCategory {
        TransactionCategory(
            id: self.id,
            name: self.name,
            iconKey: self.iconKey,
            type: type,
            isDefault: self.isDefault
        )
    }
}
