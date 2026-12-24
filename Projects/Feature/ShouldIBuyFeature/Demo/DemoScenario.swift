import ShouldIBuyDomain

// MARK: - DemoScenario

/// 데모 화면에서 고를 수 있는 살까말까 상세 구성.
enum DemoScenario: Hashable {

    /// 내가 쓴 A/B 투표. 내 댓글이 있어 글 관리와 댓글 삭제를 해 볼 수 있다.
    case choice

    /// 단품 투표.
    case single

    /// 이미 투표한 단품 투표.
    case votedSingle

    /// 링크와 이미지가 없는 선택지가 있는 A/B 투표.
    case choiceWithoutLink

    /// 메뉴에 보여 줄 이름.
    var title: String {
        switch self {
        case .choice:
            "A/B · 내 글 · 내 댓글 있음"
        case .single:
            "단품"
        case .votedSingle:
            "단품 · 이미 투표함"
        case .choiceWithoutLink:
            "A/B · 링크 · 이미지 없음"
        }
    }

    /// 구성에 해당하는 글의 식별자.
    var shouldIBuyID: ShouldIBuy.ID {
        switch self {
        case .choice:
            "post-0"
        case .single:
            "post-3"
        case .votedSingle:
            "post-1"
        case .choiceWithoutLink:
            "post-2"
        }
    }
}

// MARK: - CaseIterable

extension DemoScenario: CaseIterable {}
