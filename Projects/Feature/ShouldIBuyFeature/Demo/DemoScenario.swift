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

    /// 아직 댓글이 없는 내 단품 투표. 빈 댓글 안내가 보인다.
    case withoutComments

    /// 글 불러오기가 끝나지 않음.
    case postLoading

    /// 댓글 불러오기만 끝나지 않음.
    case commentsLoading

    /// 첫 댓글 전송만 실패함. 에러 토스트와 다시 보내기를 볼 수 있다.
    case commentSendFailure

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
        case .withoutComments:
            "단품 · 내 글 · 댓글 없음"
        case .postLoading:
            "글 로딩 중"
        case .commentsLoading:
            "댓글 로딩 중"
        case .commentSendFailure:
            "댓글 전송 실패 · 다시 보내면 성공"
        }
    }

    /// 구성에 해당하는 글의 식별자.
    var shouldIBuyID: ShouldIBuy.ID {
        switch self {
        case .choice:
            0
        case .single, .postLoading, .commentsLoading, .commentSendFailure:
            3
        case .votedSingle:
            1
        case .choiceWithoutLink:
            2
        case .withoutComments:
            8
        }
    }
}

// MARK: - CaseIterable

extension DemoScenario: CaseIterable {}
