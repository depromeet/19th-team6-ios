import SwiftUI

// MARK: - VoteButtonGroup

/// 살까말까 투표 버튼 두 개. 투표 전에는 반씩, 투표 후에는 득표 비율대로 너비를 나눈다.
/// 투표 · 취소 · 바꿔 투표는 호출한 쪽이 정하고, 이 컴포넌트는 눌린 자리만 알려 준다.
///
/// ```swift
/// VoteButtonGroup(kind: .buyOrNot, leftCount: 3, rightCount: 1, selection: .left) { side in
///     // 눌린 자리로 무엇을 할지는 호출한 쪽이 정한다.
/// }
/// ```
public struct VoteButtonGroup: View {

    /// 투표 종류. 버튼의 글자 · 아이콘 · 최소 너비가 정해진다.
    public enum Kind: CaseIterable, Sendable {

        /// 단품 투표. 사(엄지 위) / 사지마(엄지 아래).
        case buyOrNot

        /// A/B 투표. A / B.
        case choice
    }

    /// 버튼 자리.
    public enum Side: CaseIterable, Sendable {

        /// 왼쪽. 사 · A.
        case left

        /// 오른쪽. 사지마 · B.
        case right
    }

    /// 투표 종류.
    private let kind: Kind

    /// 왼쪽 선택지의 득표 수. 내 표가 있으면 포함한다.
    private let leftCount: Int

    /// 오른쪽 선택지의 득표 수. 내 표가 있으면 포함한다.
    private let rightCount: Int

    /// 내가 고른 자리. 투표 전이면 `nil`.
    private let selection: Side?

    /// 버튼을 눌렀을 때 할 일. 눌린 자리를 받는다.
    private let action: (Side) -> Void

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 투표 버튼을 만든다. 득표 수는 내 표를 포함한 값이다.
    public init(
        kind: Kind,
        leftCount: Int,
        rightCount: Int,
        selection: Side?,
        action: @escaping (Side) -> Void
    ) {
        self.kind = kind
        self.leftCount = leftCount
        self.rightCount = rightCount
        self.selection = selection
        self.action = action
    }

    /// 뷰 본문.
    public var body: some View {
        GeometryReader { proxy in
            let widths = self.buttonWidths(totalWidth: proxy.size.width)
            HStack(spacing: .s8) {
                self.button(.left, width: widths.left)
                self.button(.right, width: widths.right)
            }
        }
        .frame(height: Constants.height)
        // 투표 · 취소 · 바꿔 투표로 득표 정보가 바뀌면 너비와 모양을 애니메이션한다.
        .animation(self.voteAnimation, value: Snapshot(left: self.leftCount, right: self.rightCount, selection: self.selection))
    }

    /// 득표 정보가 바뀔 때의 애니메이션. 동작 줄이기가 켜져 있으면 없다.
    private var voteAnimation: Animation? {
        self.reduceMotion ? nil : .spring(duration: Constants.animationDuration, bounce: 0)
    }

    /// 자리에 맞는 득표 수.
    private func count(_ side: Side) -> Int {
        side == .left ? self.leftCount : self.rightCount
    }

    /// 자리에 맞는 글자.
    private func title(_ side: Side) -> String {
        switch (self.kind, side) {
        case (.buyOrNot, .left):
            "사"
        case (.buyOrNot, .right):
            "사지마"
        case (.choice, .left):
            "A"
        case (.choice, .right):
            "B"
        }
    }

    /// 자리에 맞는 아이콘. A/B 투표는 없다.
    private func icon(_ side: Side) -> Icon? {
        switch (self.kind, side) {
        case (.buyOrNot, .left):
            .like
        case (.buyOrNot, .right):
            .dislike
        case (.choice, _):
            nil
        }
    }

    /// 버튼 하나의 모양을 정하는 상태.
    private func state(_ side: Side) -> ButtonState {
        guard let selection = self.selection else {
            return .beforeVote
        }
        return selection == side ? .chosen : .notChosen
    }

    /// 투표 종류에 따른 버튼 최소 너비.
    private var minimumWidth: CGFloat {
        switch self.kind {
        case .buyOrNot:
            Constants.buyOrNotMinWidth
        case .choice:
            Constants.choiceMinWidth
        }
    }

    /// 두 버튼의 너비. 투표 전에는 반씩, 투표 후에는 득표 비율대로 나누되 최소 너비보다 좁아지지 않게 한다.
    private func buttonWidths(totalWidth: CGFloat) -> (left: CGFloat, right: CGFloat) {
        let availableWidth = max(totalWidth - Space.s8.rawValue, 0)
        let totalCount = self.leftCount + self.rightCount
        guard self.selection != nil, totalCount > 0 else {
            return (availableWidth / 2, availableWidth / 2)
        }
        let ratioWidth = availableWidth * CGFloat(self.leftCount) / CGFloat(totalCount)
        let maximumWidth = max(availableWidth - self.minimumWidth, self.minimumWidth)
        let leftWidth = min(max(ratioWidth, self.minimumWidth), maximumWidth)
        return (leftWidth, availableWidth - leftWidth)
    }

    /// 투표 버튼 하나.
    private func button(_ side: Side, width: CGFloat) -> some View {
        let state = self.state(side)
        let icon = self.icon(side)
        let title = self.title(side)
        let count = self.count(side)
        return Button {
            self.action(side)
        } label: {
            HStack(spacing: .s4) {
                if let icon {
                    IconView(icon, size: .s24)
                }
                // 안 고른 엄지 버튼은 글자를 숨기고 아이콘과 득표 수만 보여 준다.
                if state != .notChosen || icon == nil {
                    Text(title)
                }
                if state != .beforeVote {
                    Text(count, format: .number)
                }
            }
            .typography(.body3, weight: .semibold)
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(self.foreground(state))
            .frame(width: width, height: Constants.height)
            .background(self.background(state, side: side), in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(state == .beforeVote ? Text(title) : Text("\(title) \(count)표"))
        .accessibilityAddTraits(state == .chosen ? .isSelected : [])
    }

    /// 글자 · 아이콘 색.
    private func foreground(_ state: ButtonState) -> Color {
        switch state {
        case .beforeVote:
            .textIconPrimaryBk
        case .chosen:
            .textIconPrimaryWt
        case .notChosen:
            .textIconSecondary
        }
    }

    /// 배경색. 내가 고른 버튼은 왼쪽이 초록, 오른쪽이 빨강이다.
    private func background(_ state: ButtonState, side: Side) -> Color {
        switch (state, side) {
        case (.chosen, .left):
            .brand500
        case (.chosen, .right):
            Constants.rightChosenBackground
        case (.beforeVote, _), (.notChosen, _):
            .bgSecondary
        }
    }
}

// MARK: - VoteButtonGroup.Constants

private extension VoteButtonGroup {

    /// 투표 버튼에서 쓰는 수치.
    enum Constants {

        /// 버튼의 높이.
        static let height = 48.0

        /// 엄지 아이콘 버튼(사 / 사지마)의 최소 너비.
        static let buyOrNotMinWidth = 80.0

        /// 알파벳 버튼(A / B)의 최소 너비.
        static let choiceMinWidth = 68.0

        /// 득표 정보가 바뀔 때 버튼이 바뀌는 애니메이션 시간(초).
        static let animationDuration = 0.25

        /// Figma 변수가 없는 값: 오른쪽(사지마 · B)을 고른 버튼의 빨강 #EA5455.
        static let rightChosenBackground = Color(red: 234 / 255, green: 84 / 255, blue: 85 / 255)
    }
}

// MARK: - VoteButtonGroup.ButtonState

private extension VoteButtonGroup {

    /// 투표 버튼 하나의 모양을 정하는 상태.
    enum ButtonState {

        /// 아직 투표하지 않음.
        case beforeVote

        /// 내가 고른 버튼.
        case chosen

        /// 투표했지만 내가 고르지 않은 버튼.
        case notChosen
    }
}

// MARK: - VoteButtonGroup.Snapshot

private extension VoteButtonGroup {

    /// 애니메이션을 걸 기준이 되는 득표 정보.
    struct Snapshot: Equatable {

        /// 왼쪽 득표 수.
        let left: Int

        /// 오른쪽 득표 수.
        let right: Int

        /// 내가 고른 자리.
        let selection: Side?
    }
}

#Preview {
    VStack(spacing: .s16) {
        VoteButtonGroup(kind: .buyOrNot, leftCount: 0, rightCount: 0, selection: nil) { _ in }
        VoteButtonGroup(kind: .buyOrNot, leftCount: 3, rightCount: 1, selection: .left) { _ in }
        VoteButtonGroup(kind: .choice, leftCount: 1, rightCount: 3, selection: .right) { _ in }
    }
    .padding(.s20)
}
