import Foundation

// MARK: - TransactionCategory

/// 내역을 나누는 분류. 지출용인지 수입용인지는 카테고리가 정하고, 내역은 `id`로 카테고리를 가리킨다.
public struct TransactionCategory: Identifiable, Sendable {

    /// 카테고리를 구분하는 값.
    public let id: UUID

    /// 화면에 보이는 이름.
    public var name: String

    /// 사용자가 고른 아이콘의 식별자. 실제 이미지로 바꾸는 건 화면 쪽이 맡는다.
    public var iconKey: String

    /// 지출용인지 수입용인지.
    public let type: TransactionType

    /// 사용자가 직접 추가했는지. 직접 추가한 카테고리만 지울 수 있다.
    public let isCustom: Bool

    /// 카테고리를 만든다.
    public init(id: UUID = UUID(), name: String, iconKey: String, type: TransactionType, isCustom: Bool) {
        self.id = id
        self.name = name
        self.iconKey = iconKey
        self.type = type
        self.isCustom = isCustom
    }
}
