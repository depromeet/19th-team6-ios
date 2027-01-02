// MARK: - TransactionCategory

/// 내역을 나누는 분류. 지출용인지 수입용인지는 카테고리가 정한다.
public struct TransactionCategory: Identifiable, Equatable, Sendable {

    /// 카테고리를 구분하는 값. 서버가 발급한다.
    public let id: Int64

    /// 화면에 보이는 이름.
    public let name: String

    /// 사용자가 고른 아이콘의 식별자. 서버 값 그대로다(예: `food`). 실제 이미지로 바꾸는 건 화면 쪽이 맡는다.
    public let iconKey: String

    /// 지출용인지 수입용인지.
    public let type: TransactionType

    /// 처음부터 있는 기본 카테고리인지. 사용자가 추가한 카테고리면 `false`이고, 그때만 수정하거나 지울 수 있다.
    public let isDefault: Bool

    /// 카테고리를 만든다.
    public init(id: Int64, name: String, iconKey: String, type: TransactionType, isDefault: Bool) {
        self.id = id
        self.name = name
        self.iconKey = iconKey
        self.type = type
        self.isDefault = isDefault
    }
}
