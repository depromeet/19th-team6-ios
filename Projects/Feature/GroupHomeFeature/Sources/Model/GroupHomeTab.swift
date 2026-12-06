// MARK: - GroupHomeTab

/// 그룹 홈의 토글에서 고르는 탭.
public enum GroupHomeTab {

    /// 살까말까.
    case shouldIBuy

    /// 소비랭킹.
    case spendingRanking

    /// 토글 버튼에 보여 주는 이름.
    var title: String {
        switch self {
        case .shouldIBuy:
            "살까말까"
        case .spendingRanking:
            "소비랭킹"
        }
    }
}

// MARK: - CaseIterable

extension GroupHomeTab: CaseIterable {}

// MARK: - Sendable

extension GroupHomeTab: Sendable {}
