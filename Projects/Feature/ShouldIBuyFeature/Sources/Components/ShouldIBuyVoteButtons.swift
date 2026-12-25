import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyVoteButtons

/// 살까말까 투표 버튼. 투표하는 버튼과, 눌리지 않고 득표 수만 보여 주는 결과 두 가지로 쓴다.
/// 투표하는 버튼은 투표하기 전에 득표 수를 숨긴다.
public struct ShouldIBuyVoteButtons: View {

    /// 투표. 묻는 방식과 득표 수를 쓴다.
    let vote: Vote

    /// 내가 고른 선택지. 투표 전이거나 결과만 보여 주면 `nil`.
    let myChoice: Vote.Choice?

    /// 선택지를 눌렀을 때 할 일. 결과만 보여 주면 `nil`.
    let onSelect: ((Vote.Choice) -> Void)?

    /// 결과만 보여 줄 때 표를 더 많이 받은 쪽을 강조하는지. 강조하지 않으면 둘 다 회색이다.
    let highlightsLeader: Bool

    /// 투표, 내 선택, 눌렀을 때 할 일을 받아 만든다.
    public init(vote: Vote, myChoice: Vote.Choice?, onSelect: @escaping (Vote.Choice) -> Void) {
        self.vote = vote
        self.myChoice = myChoice
        self.onSelect = onSelect
        self.highlightsLeader = false
    }

    /// 눌리지 않는 투표 결과를 만든다. 표를 더 많이 받은 쪽을 강조할지 고른다.
    public init(resultOf vote: Vote, highlightsLeader: Bool) {
        self.vote = vote
        self.myChoice = nil
        self.onSelect = nil
        self.highlightsLeader = highlightsLeader
    }

    public var body: some View {
        if let options = self.options {
            if let onSelect = self.onSelect {
                let selection = self.selection(left: options.left.choice, right: options.right.choice)
                VoteButtonGroup(
                    left: options.left.item,
                    right: options.right.item,
                    highlight: selection.map { .only($0) } ?? .both,
                    showsCounts: selection != nil
                ) { side in
                    onSelect(side == .left ? options.left.choice : options.right.choice)
                }
            } else {
                let leadingSide = self.leadingSide(left: options.left.choice, right: options.right.choice)
                VoteButtonGroup(
                    left: options.left.item,
                    right: options.right.item,
                    highlight: leadingSide.map { .only($0) } ?? .none,
                    showsCounts: true
                )
            }
        }
    }

    /// 왼쪽, 오른쪽 버튼의 선택지와 표시 값. 고를 상품이 둘보다 적으면 `nil`.
    private var options: (left: Option, right: Option)? {
        switch self.vote.kind {
        case .single:
            return (
                Option(choice: .buy, item: .init(title: "사", icon: .likeFill, count: self.vote.count(for: .buy))),
                Option(
                    choice: .notBuy,
                    item: .init(
                        title: "사지마",
                        icon: .dislikeFill,
                        count: self.vote.count(for: .notBuy),
                        tone: .red
                    )
                )
            )
        case let .choice(products):
            // TODO: VoteButtonGroup이 여러 개를 받게 되면 상품 개수만큼 선택지를 만든다. 지금은 앞의 두 개만 쓴다.
            guard products.count >= 2 else { return nil }

            let optionA = Vote.Choice.product(products[0].id)
            let optionB = Vote.Choice.product(products[1].id)
            return (
                Option(choice: optionA, item: .init(title: "A", count: self.vote.count(for: optionA))),
                Option(choice: optionB, item: .init(title: "B", count: self.vote.count(for: optionB)))
            )
        }
    }

    /// 강조할 버튼 자리. 표를 더 많이 받은 쪽이고, 표가 같거나 강조하지 않으면 `nil`.
    private func leadingSide(left: Vote.Choice, right: Vote.Choice) -> VoteButtonGroup.Side? {
        let leftCount = self.vote.count(for: left)
        let rightCount = self.vote.count(for: right)
        guard self.highlightsLeader, leftCount != rightCount else { return nil }

        return leftCount > rightCount ? .left : .right
    }

    /// 내 선택이 있는 버튼 자리.
    private func selection(left: Vote.Choice, right: Vote.Choice) -> VoteButtonGroup.Side? {
        switch self.myChoice {
        case left:
            .left
        case right:
            .right
        default:
            nil
        }
    }
}

// MARK: - ShouldIBuyVoteButtons.Option

private extension ShouldIBuyVoteButtons {

    /// 버튼 하나의 선택지와 표시 값.
    struct Option {

        /// 누르면 고르는 선택지.
        let choice: Vote.Choice

        /// DesignSystem에 넘길 표시 값.
        let item: VoteButtonGroup.Item
    }
}

#Preview {
    VStack(spacing: .s16) {
        ShouldIBuyVoteButtons(
            vote: Vote(
                kind: .single(.init(id: 0, price: 10000, imageURLs: [], link: nil)),
                counts: [.buy: 3, .notBuy: 1],
                closesAt: .now,
                decision: nil
            ),
            myChoice: .buy
        ) { _ in }
        ShouldIBuyVoteButtons(
            vote: Vote(
                kind: .choice([
                    .init(id: 0, price: 10000, imageURLs: [], link: nil),
                    .init(id: 1, price: 20000, imageURLs: [], link: nil)
                ]),
                counts: [:],
                closesAt: .now,
                decision: nil
            ),
            myChoice: nil
        ) { _ in }
        ShouldIBuyVoteButtons(
            resultOf: Vote(
                kind: .single(.init(id: 0, price: 10000, imageURLs: [], link: nil)),
                counts: [.buy: 3, .notBuy: 1],
                closesAt: .now,
                decision: nil
            ),
            highlightsLeader: true
        )
    }
    .padding(.s20)
}
