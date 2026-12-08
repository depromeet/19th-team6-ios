import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyVoteButtons

/// 살까말까 투표 버튼.
struct ShouldIBuyVoteButtons: View {

    /// 투표 종류.
    let voteType: ShouldIBuyPost.VoteType

    /// 투표 현황.
    let voteStatus: VoteStatus

    /// 선택지를 눌렀을 때 할 일.
    let onSelect: (VoteStatus.Choice) -> Void

    var body: some View {
        VoteButtonGroup(left: self.items.left, right: self.items.right, selection: self.selection) { side in
            self.onSelect(side == .left ? .first : .second)
        }
    }

    /// 버튼에 넘길 값.
    private var items: (left: VoteButtonGroup.Item, right: VoteButtonGroup.Item) {
        let firstCount = self.voteStatus.firstCount
        let secondCount = self.voteStatus.secondCount
        switch self.voteType {
        case .single:
            return (
                .init(title: "사", icon: .like, count: firstCount),
                .init(title: "사지마", icon: .dislike, count: secondCount)
            )
        case .choice:
            return (
                .init(title: "A", count: firstCount),
                .init(title: "B", count: secondCount)
            )
        }
    }

    /// 선택한 버튼 자리.
    private var selection: VoteButtonGroup.Side? {
        switch self.voteStatus.myChoice {
        case .first:
            .left
        case .second:
            .right
        case nil:
            nil
        }
    }
}

#Preview {
    VStack(spacing: .s16) {
        ShouldIBuyVoteButtons(
            voteType: .single(.init(imageURL: nil, price: 10000)),
            voteStatus: VoteStatus(firstCount: 3, secondCount: 1, myChoice: .first)
        ) { _ in }
        ShouldIBuyVoteButtons(
            voteType: .choice(
                optionA: .init(imageURL: nil, price: 10000),
                optionB: .init(imageURL: nil, price: 20000)
            ),
            voteStatus: VoteStatus(firstCount: 0, secondCount: 0)
        ) { _ in }
    }
    .padding(.s20)
}
