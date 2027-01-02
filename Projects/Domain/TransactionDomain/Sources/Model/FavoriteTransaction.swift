// MARK: - FavoriteTransaction

/// 자주 쓰는 내역을 빨리 적으려고 저장해 둔 틀 한 건. 실제로 쓴 돈이 아니라서 날짜가 없고 합계에도 들어가지 않는다.
/// 지출인지 수입인지는 `Transaction`처럼 `category`의 종류가 정한다.
public struct FavoriteTransaction: Identifiable, Equatable, Sendable {

    /// 한 사람이 저장할 수 있는 즐겨찾기의 최대 개수.
    public static let maximumCount = 14

    /// 즐겨찾기를 구분하는 값. 서버가 저장할 때 발급한다.
    public let id: Int64

    /// 내역을 적을 때 들어갈 카테고리. 즐겨찾기를 불러온 시점의 값이다.
    public let category: TransactionCategory

    /// 금액(원). 0보다 크다.
    public let amount: Int

    /// 사용자가 입력한 내용.
    public let content: String

    /// 즐겨찾기 한 건을 만든다.
    public init(id: Int64, category: TransactionCategory, amount: Int, content: String) {
        self.id = id
        self.category = category
        self.amount = amount
        self.content = content
    }
}
