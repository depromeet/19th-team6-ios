import ShouldIBuyDomain

// MARK: - ShouldIBuyTab

/// 그룹 홈에서 살까말까를 나눠 보여 주는 탭.
enum ShouldIBuyTab: CaseIterable {

    /// 내 그룹들에 올라온 남의 글.
    case group

    /// 내가 올린 글.
    case mine

    /// 이 탭에 보여 줄 살까말까인지.
    func contains(_ summary: ShouldIBuySummary) -> Bool {
        switch self {
        case .group: !summary.isMine
        case .mine: summary.isMine
        }
    }
}
