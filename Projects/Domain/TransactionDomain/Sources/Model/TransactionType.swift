// MARK: - TransactionType

/// 내역이 지출인지 수입인지. 카테고리가 지출용·수입용으로 나뉘고, 내역은 고른 카테고리를 따른다.
public enum TransactionType: Sendable {

    /// 지출. 하루 지출 합계에 들어간다.
    case expense

    /// 수입. 지출 합계에 더하지 않는다.
    case income
}
