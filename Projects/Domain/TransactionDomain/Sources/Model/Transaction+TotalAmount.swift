/// 내역 여러 건의 합계.
public extension Sequence<Transaction> {

    /// 지출이나 수입 중 `type`인 내역의 금액 합계(원). 없으면 0이다.
    ///
    /// ```swift
    /// let expense = transactions.totalAmount(of: .expense)
    /// ```
    func totalAmount(of type: TransactionType) -> Int {
        self.reduce(0) { $1.category.type == type ? $0 + $1.amount : $0 }
    }
}
