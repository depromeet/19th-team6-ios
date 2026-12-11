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

    /// 내 글의 결과. 누를 수 없다. 두 쪽을 다른 색으로 칠하고, 표 수만큼 너비를 나눠 표가 오면 움직인다.
    private var myResult: some View {
        GeometryReader { proxy in
            let widths = self.resultWidths(totalWidth: proxy.size.width)
            HStack(spacing: .s8) {
                self.resultCapsule(isFirst: true, count: self.voteStatus.firstCount)
                    .frame(width: widths.first)
                self.resultCapsule(isFirst: false, count: self.voteStatus.secondCount)
                    .frame(width: widths.second)
            }
        }
        .frame(height: 48)
        .animation(
            .spring(duration: 0.25, bounce: 0),
            value: [self.voteStatus.firstCount, self.voteStatus.secondCount]
        )
    }

    /// 표 수에 비례한 두 칸의 너비. 표가 없으면 반씩 나눈다.
    private func resultWidths(totalWidth: CGFloat) -> (first: CGFloat, second: CGFloat) {
        let available = max(totalWidth - Space.s8.rawValue, 0)
        let total = self.voteStatus.firstCount + self.voteStatus.secondCount
        guard total > 0 else { return (available / 2, available / 2) }
        let minimum: CGFloat = 96
        let ratio = available * CGFloat(self.voteStatus.firstCount) / CGFloat(total)
        let first = min(max(ratio, minimum), max(available - minimum, minimum))
        return (first, available - first)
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
                .contentTransition(.numericText(value: Double(count)))
        }
        .typography(.body3, weight: .semibold)
        .lineLimit(1)
        .fixedSize()
        .foregroundStyle(.textIconPrimaryWt)
        .frame(maxWidth: .infinity, minHeight: 48)
        .background(isFirst ? Color.brand500 : Self.secondColor, in: .capsule)
    }

    /// 사지마(B) 쪽 색. 투표 버튼에서 오른쪽을 고를 때 쓰는 빨강 #EA5455와 같다.
    private static let secondColor = Color(red: 234 / 255, green: 84 / 255, blue: 85 / 255)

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
