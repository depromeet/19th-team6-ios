// MARK: - CategorizedTransaction

/// 내역과 그 내역이 가리키는 카테고리. 목록에 아이콘·이름을 함께 보여 줄 때 쓴다.
public struct CategorizedTransaction: Identifiable, Sendable {

    /// 내역.
    public let transaction: Transaction

    /// 내역의 카테고리. 찾을 수 없으면 `nil`.
    public let category: TransactionCategory?

    /// 내역의 `id`.
    public var id: Transaction.ID { self.transaction.id }

    /// 지출인지 수입인지. 카테고리를 찾을 수 없으면 나간 돈이 합계에서 빠지지 않도록 지출로 본다.
    public var kind: TransactionCategory.Kind { self.category?.kind ?? .expense }

    /// 내역과 카테고리를 묶는다.
    public init(transaction: Transaction, category: TransactionCategory?) {
        self.transaction = transaction
        self.category = category
    }
}

extension CategorizedTransaction {

    /// 내역마다 `categories`에서 카테고리를 찾아 묶는다.
    static func make(_ transactions: [Transaction], categories: [TransactionCategory]) -> [CategorizedTransaction] {
        let categoryByID = Dictionary(categories.map { ($0.id, $0) }) { first, _ in first }

        return transactions.map { CategorizedTransaction(transaction: $0, category: categoryByID[$0.categoryID]) }
    }
}
