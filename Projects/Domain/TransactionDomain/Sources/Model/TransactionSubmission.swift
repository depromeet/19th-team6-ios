import Foundation

// MARK: - TransactionSubmission

/// 저장해 달라고 넘기는 내역 한 건. `id`는 저장할 때 붙으므로 없고, 저장된 내역은 `Transaction`으로 받는다.
/// 지출인지 수입인지는 `Transaction`처럼 `category`의 종류가 정한다.
public struct TransactionSubmission: Sendable {

    /// 내역을 넣을 카테고리.
    public let category: TransactionCategory

    /// 금액(원). 0보다 크다.
    public let amount: Int

    /// 사용자가 입력한 내용.
    public let content: String

    /// 내역이 속할 날짜. 시각은 쓰지 않고 날짜만 의미가 있다.
    public let date: Date

    /// 저장할 내역 한 건을 만든다.
    public init(category: TransactionCategory, amount: Int, content: String, date: Date) {
        self.category = category
        self.amount = amount
        self.content = content
        self.date = date
    }
}
