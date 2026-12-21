import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyVoteButtons

/// 살까말까 투표 버튼.
public struct ShouldIBuyVoteButtons: View {

    /// 투표. 묻는 방식과 득표 수를 쓴다.
    let vote: Vote

    /// 내가 고른 선택지. 투표 전이면 `nil`.
    let myChoice: Vote.Choice?

    /// 선택지를 눌렀을 때 할 일.
    let onSelect: (Vote.Choice) -> Void

    /// 투표, 내 선택, 눌렀을 때 할 일을 받아 만든다.
    public init(vote: Vote, myChoice: Vote.Choice?, onSelect: @escaping (Vote.Choice) -> Void) {
        self.vote = vote
        self.myChoice = myChoice
        self.onSelect = onSelect
    }

    public var body: some View {
        if let buttons = self.buttons {
            VoteButtonGroup(
                left: buttons.left.item,
                right: buttons.right.item,
                selection: self.selection(left: buttons.left.choice, right: buttons.right.choice)
            ) { side in
                self.onSelect(side == .left ? buttons.left.choice : buttons.right.choice)
            }
        }
    }

    /// 왼쪽, 오른쪽 버튼의 선택지와 표시 값. 고를 상품이 둘보다 적으면 `nil`.
    private var buttons: (left: Button, right: Button)? {
        switch self.vote.kind {
        case .single:
            return (
                Button(choice: .buy, item: .init(title: "사", icon: .like, count: self.vote.count(for: .buy))),
                Button(
                    choice: .notBuy,
                    item: .init(
                        title: "사지마",
                        icon: .dislike,
                        count: self.vote.count(for: .notBuy),
                        tone: .red
                    )
                )
            )
        case let .choice(products):
            guard products.count >= 2 else { return nil }

            let optionA = Vote.Choice.product(products[0].id)
            let optionB = Vote.Choice.product(products[1].id)
            return (
                Button(choice: optionA, item: .init(title: "A", count: self.vote.count(for: optionA))),
                Button(choice: optionB, item: .init(title: "B", count: self.vote.count(for: optionB)))
            )
        }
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

// MARK: - ShouldIBuyVoteButtons.Button

private extension ShouldIBuyVoteButtons {

    /// 버튼 하나의 선택지와 표시 값.
    struct Button {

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
                kind: .single(.init(id: "a", price: 10000, imageURLs: [], link: nil)),
                counts: [.buy: 3, .notBuy: 1],
                closesAt: .now,
                decision: nil
            ),
            myChoice: .buy
        ) { _ in }
        ShouldIBuyVoteButtons(
            vote: Vote(
                kind: .choice([
                    .init(id: "a", price: 10000, imageURLs: [], link: nil),
                    .init(id: "b", price: 20000, imageURLs: [], link: nil)
                ]),
                counts: [:],
                closesAt: .now,
                decision: nil
            ),
            myChoice: nil
        ) { _ in }
    }
    .padding(.s20)
}
