import Foundation

// MARK: - Transaction

/// 지출 또는 수입 한 건. 금액은 항상 양수로 들고, 지출인지 수입인지는 `category`의 종류가 정한다.
/// 고칠 땐 값을 하나씩 바꾸지 않고 새 값으로 통째로 바꾼다.
public struct Transaction: Identifiable, Equatable, Sendable {

    /// 내역을 구분하는 값. 서버가 내역을 저장할 때 발급한다.
    public let id: Int64

    /// 이 내역이 속한 카테고리. 내역을 불러온 시점의 값이라, 카테고리를 고치면 내역을 다시 불러와야 반영된다.
    public let category: TransactionCategory

    /// 금액(원). 0보다 크다.
    public let amount: Int

    /// 사용자가 입력한 내용.
    public let content: String

    /// 내역이 속한 날짜. 시각은 쓰지 않고 날짜만 의미가 있다.
    public let date: Date

    /// 내역 한 건을 만든다.
    public init(id: Int64, category: TransactionCategory, amount: Int, content: String, date: Date) {
        self.id = id
        self.category = category
        self.amount = amount
        self.content = content
        self.date = date
    }
}
