// MARK: - FavoriteTransactionSubmission

/// 추가해 달라고 넘기는 즐겨찾기. `id`는 저장할 때 붙으므로 없고, 저장된 즐겨찾기는 `FavoriteTransaction`으로 받는다.
public struct FavoriteTransactionSubmission: Equatable, Sendable {

    /// 내역을 적을 때 들어갈 카테고리.
    public let category: TransactionCategory

    /// 금액(원). 0보다 크다.
    public let amount: Int

    /// 사용자가 입력한 내용.
    public let content: String

    /// 추가할 즐겨찾기를 만든다.
    public init(category: TransactionCategory, amount: Int, content: String) {
        self.category = category
        self.amount = amount
        self.content = content
    }
}
