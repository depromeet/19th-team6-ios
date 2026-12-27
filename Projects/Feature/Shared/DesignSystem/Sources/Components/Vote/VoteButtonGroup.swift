import SwiftUI

// MARK: - VoteButtonGroup

/// 투표 버튼 두 개. 가운데 얇은 틈만 두고 한 알약처럼 이어지며, 바깥쪽 모서리만 둥글다.
public struct VoteButtonGroup: View {

    /// 버튼 하나에 보여 줄 값.
    public struct Item: Sendable {

        /// 선택했을 때의 배경 톤.
        public enum Tone: Sendable {

            /// 초록.
            case green

            /// 빨강.
            case red
        }

        /// 버튼 글자.
        let title: String

        /// 버튼 아이콘.
        let icon: Icon?

        /// 버튼 숫자.
        let count: Int

        /// 선택했을 때의 배경 톤.
        let tone: Tone

        /// 버튼에 보여 줄 값을 만든다.
        public init(title: String, icon: Icon? = nil, count: Int, tone: Tone = .green) {
            self.title = title
            self.icon = icon
            self.count = count
            self.tone = tone
        }
    }

    // TODO: 선택지가 늘어날 수 있게 왼쪽 · 오른쪽 고정 구조 개선하기
    /// 버튼 자리.
    public enum Side: CaseIterable, Sendable {

        /// 왼쪽.
        case left

        /// 오른쪽.
        case right
    }

    /// 왼쪽 버튼의 값.
    private let left: Item

    /// 오른쪽 버튼의 값.
    private let right: Item

    /// 선택한 자리.
    private let selection: Side?

    /// 버튼을 눌렀을 때 할 일.
    private let action: (Side) -> Void

    /// 투표 버튼을 만든다.
    public init(
        left: Item,
        right: Item,
        selection: Side?,
        action: @escaping (Side) -> Void
    ) {
        self.left = left
        self.right = right
        self.selection = selection
        self.action = action
    }

    /// 뷰 본문.
    public var body: some View {
        GeometryReader { proxy in
            let widths = self.buttonWidths(totalWidth: proxy.size.width)
            HStack(spacing: Constants.gap) {
                self.button(.left, width: widths.left)
                self.button(.right, width: widths.right)
            }
        }
        .frame(height: Constants.height)
        .animation(
            .spring(duration: Constants.animationDuration, bounce: 0),
            value: Snapshot(left: self.left.count, right: self.right.count, selection: self.selection)
        )
    }

    /// 두 버튼의 너비.
    private func buttonWidths(totalWidth: CGFloat) -> (left: CGFloat, right: CGFloat) {
        let availableWidth = max(totalWidth - Constants.gap, 0)
        let totalCount = self.left.count + self.right.count
        guard self.selection != nil, totalCount > 0 else {
            return (availableWidth / 2, availableWidth / 2)
        }
        let hasIcon = self.left.icon != nil || self.right.icon != nil
        let minimumWidth = hasIcon ? Constants.iconMinWidth : Constants.textMinWidth
        let ratioWidth = availableWidth * CGFloat(self.left.count) / CGFloat(totalCount)
        // TODO: 공간이 좁을 때 오른쪽 버튼 너비가 음수가 되지 않게 처리하기
        let maximumWidth = max(availableWidth - minimumWidth, minimumWidth)
        let leftWidth = min(max(ratioWidth, minimumWidth), maximumWidth)
        return (leftWidth, availableWidth - leftWidth)
    }

    /// 투표 버튼 하나.
    private func button(_ side: Side, width: CGFloat) -> some View {
        let item = self.item(side)
        let isSelected = self.selection == side
        let isUnselected = self.selection != nil && !isSelected
        return Button {
            self.action(side)
        } label: {
            HStack(spacing: .s4) {
                if let icon = item.icon {
                    IconView(icon, size: .s24)
                }
                if !isUnselected || item.icon == nil {
                    Text(item.title)
                }
                if self.selection != nil {
                    Text(item.count, format: .number)
                }
            }
            .typography(.body3, weight: .semibold)
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(self.foreground(side))
            .frame(width: width, height: Constants.height)
            .background(self.background(side), in: self.shape(side))
            .contentShape(self.shape(side))
        }
        .buttonStyle(.dsPlain)
        .accessibilityLabel(self.selection == nil ? Text(item.title) : Text("\(item.title) \(item.count)표"))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// 버튼 모양. 바깥쪽 모서리만 둥글고 가운데 쪽은 각져 있다.
    private func shape(_ side: Side) -> UnevenRoundedRectangle {
        let outer = Constants.height / 2
        return UnevenRoundedRectangle(
            topLeadingRadius: side == .left ? outer : 0,
            bottomLeadingRadius: side == .left ? outer : 0,
            bottomTrailingRadius: side == .right ? outer : 0,
            topTrailingRadius: side == .right ? outer : 0
        )
    }

    /// 글자 · 아이콘 색.
    private func foreground(_ side: Side) -> Color {
        guard let selection = self.selection else {
            return .textIconPrimaryBk
        }
        return selection == side ? .textIconPrimaryWt : .textIconSecondary
    }

    /// 배경색.
    private func background(_ side: Side) -> Color {
        guard self.selection == side else {
            return .bgSecondary
        }
        switch self.item(side).tone {
        case .green:
            return .brand500
        case .red:
            return Constants.redBackground
        }
    }

    /// 자리에 놓인 버튼의 값.
    private func item(_ side: Side) -> Item {
        switch side {
        case .left:
            self.left
        case .right:
            self.right
        }
    }
}

// MARK: - VoteButtonGroup.Constants

private extension VoteButtonGroup {

    /// 투표 버튼에서 쓰는 수치.
    enum Constants {

        /// 버튼의 높이.
        static let height = 48.0

        /// 두 버튼 사이의 틈.
        static let gap: CGFloat = Space.s2.rawValue

        /// 아이콘 버튼의 최소 너비.
        static let iconMinWidth = 80.0

        /// 글자 버튼의 최소 너비.
        static let textMinWidth = 68.0

        /// 애니메이션 시간(초).
        static let animationDuration = 0.25

        /// Figma 변수가 없는 값: 빨강 톤 버튼을 선택했을 때의 배경 #EA5455.
        static let redBackground = Color(red: 234 / 255, green: 84 / 255, blue: 85 / 255)
    }
}

// MARK: - VoteButtonGroup.Snapshot

private extension VoteButtonGroup {

    /// 애니메이션 기준 값.
    struct Snapshot: Equatable {

        /// 왼쪽 숫자.
        let left: Int

        /// 오른쪽 숫자.
        let right: Int

        /// 선택한 자리.
        let selection: Side?
    }
}

#Preview {
    VStack(spacing: .s16) {
        VoteButtonGroup(
            left: .init(title: "사", icon: .like, count: 3),
            right: .init(title: "사지마", icon: .dislike, count: 1, tone: .red),
            selection: .right
        ) { _ in }
        VoteButtonGroup(
            left: .init(title: "A", count: 1),
            right: .init(title: "B", count: 3),
            selection: nil
        ) { _ in }
    }
    .padding(.s20)
}
