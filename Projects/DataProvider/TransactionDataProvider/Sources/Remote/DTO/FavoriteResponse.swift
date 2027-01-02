import Foundation

import TransactionDomain

// MARK: - FavoriteListResponse

/// `GET /api/v1/favorites`의 `data`. 쓰는 필드만 읽는다.
struct FavoriteListResponse: Decodable, Sendable {

    /// 즐겨찾기 전체. 서버 정렬 순서다.
    let favorites: [FavoriteResponse]
}

// MARK: - FavoriteResponse

/// 서버가 주는 즐겨찾기 한 건.
struct FavoriteResponse: Decodable, Sendable {

    /// 서버가 발급한 즐겨찾기 ID.
    let id: Int64

    /// 지출인지 수입인지.
    let type: TransactionTypeDTO

    /// 즐겨찾기가 가리키는 카테고리 ID.
    let categoryId: Int64

    /// 즐겨찾기가 가리키는 카테고리의 이름.
    let categoryName: String

    /// 즐겨찾기가 가리키는 카테고리의 아이콘 키. 예: `"food"`.
    let categoryIconKey: String

    /// 즐겨찾기가 가리키는 카테고리가 기본 카테고리인지. 사용자가 추가한 카테고리면 `false`다.
    let categoryIsDefault: Bool

    /// 사용자가 입력한 내용.
    let content: String

    /// 금액(원).
    let amount: Int
}

// MARK: - 도메인 변환

extension FavoriteResponse {

    /// 도메인 즐겨찾기로 바꾼다.
    func toDomain() -> FavoriteTransaction {
        FavoriteTransaction(
            id: self.id,
            category: TransactionCategory(
                id: self.categoryId,
                name: self.categoryName,
                iconKey: self.categoryIconKey,
                type: self.type.toDomain(),
                isDefault: self.categoryIsDefault
            ),
            amount: self.amount,
            content: self.content
        )
    }
}
