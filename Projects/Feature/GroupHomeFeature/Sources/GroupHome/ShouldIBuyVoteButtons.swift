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

    /// 내 글인지. 내 글은 투표하지 못하고 결과만 본다.
    var isMine = false

    /// 내 글 결과 칸의 바탕색.
    var resultBackground: Color = .bgSecondary

    /// 선택지를 눌렀을 때 할 일.
    let onSelect: (VoteStatus.Choice) -> Void

    var body: some View {
        if self.isMine {
            self.myResult
        } else {
            VoteButtonGroup(left: self.items.left, right: self.items.right, selection: self.selection) { side in
                self.onSelect(side == .left ? .first : .second)
            }
        }
    }

    /// 내 글의 결과. 누를 수 없다.
    @ViewBuilder
    private var myResult: some View {
        if self.voteStatus.firstCount + self.voteStatus.secondCount == 0 {
            Text("아직 투표한 친구가 없어요")
                .typography(.body3, weight: .semibold)
                .foregroundStyle(.textIconSecondary)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(self.resultBackground, in: .capsule)
        } else {
            HStack(spacing: .s8) {
                self.resultCapsule(isFirst: true, count: self.voteStatus.firstCount)
                self.resultCapsule(isFirst: false, count: self.voteStatus.secondCount)
            }
        }
    }

    /// 결과 한 칸.
    private func resultCapsule(isFirst: Bool, count: Int) -> some View {
        let isSingle = if case .single = self.voteType { true } else { false }
        return HStack(spacing: .s4) {
            if isSingle {
                IconView(isFirst ? .like : .dislike, size: .s24)
            }
            Text(isSingle ? (isFirst ? "사" : "사지마") : (isFirst ? "A" : "B"))
            Text(count, format: .number)
        }
        .typography(.body3, weight: .semibold)
        .lineLimit(1)
        .foregroundStyle(.textIconSecondary)
        .frame(maxWidth: .infinity, minHeight: 48)
        .background(self.resultBackground, in: .capsule)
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
