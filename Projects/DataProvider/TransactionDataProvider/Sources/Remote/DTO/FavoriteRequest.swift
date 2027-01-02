import TransactionDomain

// MARK: - FavoriteCreateRequest

/// `POST /api/v1/favorites`의 바디. 이미 있는 내역으로 추가하는 `transactionId`는 쓰지 않는다.
struct FavoriteCreateRequest: Encodable, Sendable {

    /// 카테고리 ID.
    let categoryId: Int64

    /// 사용자가 입력한 내용. 서버는 20자까지 받는다.
    let content: String

    /// 금액(원). 서버는 1부터 99,999,999까지 받는다.
    let amount: Int

    /// 도메인 값으로 바디를 만든다.
    init(_ favorite: FavoriteTransactionSubmission) {
        self.categoryId = favorite.category.id
        self.content = favorite.content
        self.amount = favorite.amount
    }
}
