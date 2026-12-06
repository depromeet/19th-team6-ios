import ShouldIBuyDomain

// MARK: - DemoScenario

/// 데모 화면에서 고를 수 있는 살까말까 상세 구성.
enum DemoScenario: Hashable {

    /// 단품 투표.
    case single

    /// A/B 투표.
    case choice

    /// 이미 투표한 단품 투표.
    case votedSingle

    /// 링크와 이미지가 없는 선택지가 있는 A/B 투표.
    case choiceWithoutLink

    /// 본문이 긴 단품 투표.
    case longContent

    /// 메뉴에 보여 줄 이름.
    var title: String {
        switch self {
        case .single:
            "단품"
        case .choice:
            "A/B"
        case .votedSingle:
            "단품 · 이미 투표함"
        case .choiceWithoutLink:
            "A/B · 링크 · 이미지 없음"
        case .longContent:
            "단품 · 긴 본문"
        }
    }

    /// 구성에 해당하는 글의 식별자.
    var postID: ShouldIBuyPost.ID {
        switch self {
        case .single:
            SampleData.single.id
        case .choice:
            SampleData.choice.id
        case .votedSingle:
            SampleData.votedSingle.id
        case .choiceWithoutLink:
            SampleData.choiceWithoutLink.id
        case .longContent:
            SampleData.longContent.id
        }
    }
}

// MARK: - CaseIterable

extension DemoScenario: CaseIterable {}
