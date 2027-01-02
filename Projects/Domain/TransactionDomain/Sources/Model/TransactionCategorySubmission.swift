// MARK: - TransactionCategorySubmission

/// 추가해 달라고 넘기는 카테고리. `id`는 저장할 때 붙으므로 없고, 저장된 카테고리는 `TransactionCategory`로 받는다.
public struct TransactionCategorySubmission: Equatable, Sendable {

    /// 화면에 보일 이름.
    public let name: String

    /// 사용자가 고른 아이콘의 식별자. 예: `food`.
    public let iconKey: String

    /// 지출용인지 수입용인지.
    public let type: TransactionType

    /// 추가할 카테고리를 만든다.
    public init(name: String, iconKey: String, type: TransactionType) {
        self.name = name
        self.iconKey = iconKey
        self.type = type
    }
}
