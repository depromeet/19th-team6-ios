import TransactionDomain

// MARK: - FavoriteRequest

/// 서버로 보내는 즐겨찾기 한 건. 추가할 때와 수정할 때 모양이 같다. 이미 있는 내역의 내용을 쓰는 `transactionId`는 보내지 않는다.
struct FavoriteRequest: Encodable, Sendable {

    /// 카테고리 ID.
    let categoryId: Int64

    /// 사용자가 입력한 내용. 서버는 20자까지 받는다.
    let content: String

    /// 금액(원). 서버는 1부터 99,999,999까지 받는다.
    let amount: Int

    /// 도메인 값으로 바디를 만든다.
    init(category: TransactionCategory, amount: Int, content: String) {
        self.categoryId = category.id
        self.content = content
        self.amount = amount
    }
}
