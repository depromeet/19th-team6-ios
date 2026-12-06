import DesignSystem
import ShouldIBuyDomain

// MARK: - VoteButtonGroup.Kind

extension VoteButtonGroup.Kind {

    /// 살까말까 투표 종류에 맞는 버튼 종류.
    init(_ vote: ShouldIBuyPost.Vote) {
        switch vote {
        case .single:
            self = .buyOrNot
        case .choice:
            self = .choice
        }
    }
}

// MARK: - VoteButtonGroup.Side

extension VoteButtonGroup.Side {

    /// 도메인 선택지에 맞는 버튼 자리.
    init(_ choice: VoteTally.Choice) {
        switch choice {
        case .left:
            self = .left
        case .right:
            self = .right
        }
    }
}

// MARK: - VoteTally.Choice

extension VoteTally.Choice {

    /// 버튼 자리에 맞는 도메인 선택지.
    init(_ side: VoteButtonGroup.Side) {
        switch side {
        case .left:
            self = .left
        case .right:
            self = .right
        }
    }
}
