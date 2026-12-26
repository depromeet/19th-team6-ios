import SwiftUI

// MARK: - VoteButtonGroup

/// Figma `vote_option` 두 개를 나란히 놓은 투표 버튼. 득표 수를 숨기면 너비가 같고, 보여 주면 득표 수에 따라 너비가 나뉜다.
/// 득표 수가 나타나면 너비와 색이 바뀌는 동안 글자가 위로 빠지고 숫자가 아래에서 올라온다. 한쪽만 강조하면 그쪽 아이콘이 한 번 끄덕인다.
/// 득표 수를 언제 보여 주고 어느 쪽을 강조할지는 쓰는 쪽이 정한다.
///
/// ```swift
/// // 득표 수를 숨긴 버튼
/// VoteButtonGroup(left: left, right: right, highlight: .both, showsCounts: false) { side in select(side) }
///
/// // 왼쪽을 강조하고 득표 수를 보여 주는 버튼
/// VoteButtonGroup(left: left, right: right, highlight: .only(.left), showsCounts: true) { side in select(side) }
///
/// // 눌리지 않는 결과
/// VoteButtonGroup(left: left, right: right, highlight: .none, showsCounts: true)
/// ```
public struct VoteButtonGroup: View {

    /// 버튼 하나에 보여 줄 값.
    public struct Item: Sendable {

        /// 버튼의 색 톤.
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

        /// 버튼의 색 톤.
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

    /// 톤의 색으로 그릴 쪽. 나머지는 회색이다.
    public enum Highlight: Equatable, Sendable {

        /// 둘 다.
        case both

        /// 한쪽만.
        case only(Side)

        /// 둘 다 회색.
        case none
    }

    /// 왼쪽 버튼의 값.
    private let left: Item

    /// 오른쪽 버튼의 값.
    private let right: Item

    /// 톤의 색으로 그릴 쪽.
    private let highlight: Highlight

    /// 득표 수를 보여 주는지.
    private let showsCounts: Bool

    /// 버튼을 눌렀을 때 할 일. 눌리지 않으면 `nil`이다.
    private let action: ((Side) -> Void)?

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 투표 버튼을 만든다. 눌렀을 때 할 일을 넘기지 않으면 눌리지 않는다.
    public init(
        left: Item,
        right: Item,
        highlight: Highlight,
        showsCounts: Bool,
        action: ((Side) -> Void)? = nil
    ) {
        self.left = left
        self.right = right
        self.highlight = highlight
        self.showsCounts = showsCounts
        self.action = action
    }

    /// 뷰 본문.
    public var body: some View {
        GeometryReader { proxy in
            // 너비는 이 레이아웃만 움직이고 버튼 안쪽은 그대로 따라간다. 안쪽도 따로 움직이면 누른 버튼만 늦어져 틈이 벌어진다.
            VotePairLayout(leftWidth: self.leftWidth(totalWidth: proxy.size.width), gap: Constant.Layout.gap) {
                self.button(.left)
                self.button(.right)
            }
        }
        .frame(height: Constant.Layout.height)
        .dsAnimation(
            .voteResize,
            value: Snapshot(
                left: self.left.count,
                right: self.right.count,
                highlight: self.highlight,
                showsCounts: self.showsCounts
            )
        )
    }

    /// 왼쪽 버튼의 너비. 나머지는 오른쪽 버튼이 쓴다.
    private func leftWidth(totalWidth: CGFloat) -> CGFloat {
        let availableWidth = max(totalWidth - Constant.Layout.gap, 0)
        let totalCount = self.left.count + self.right.count
        guard self.showsCounts, totalCount > 0 else {
            return availableWidth / 2
        }
        let hasIcon = self.left.icon != nil || self.right.icon != nil
        let minimumWidth = hasIcon ? Constant.Layout.iconMinWidth : Constant.Layout.textMinWidth
        let ratioWidth = availableWidth * CGFloat(self.left.count) / CGFloat(totalCount)
        // TODO: 공간이 좁을 때 오른쪽 버튼 너비가 음수가 되지 않게 처리하기
        let maximumWidth = max(availableWidth - minimumWidth, minimumWidth)
        return min(max(ratioWidth, minimumWidth), maximumWidth)
    }

    /// 투표 버튼 하나. 할 일이 없으면 눌리지 않는다.
    @ViewBuilder
    private func button(_ side: Side) -> some View {
        let item = self.item(side)
        let accessibilityLabel = self.showsCounts ? "\(item.title) \(item.count)표" : item.title
        if let action = self.action {
            Button {
                action(side)
            } label: {
                self.label(side)
            }
            .buttonStyle(VoteButtonStyle())
            .accessibilityLabel(accessibilityLabel)
            .accessibilityAddTraits(self.highlight == .only(side) ? .isSelected : [])
        } else {
            self.label(side)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(accessibilityLabel)
        }
    }

    /// 버튼의 모양.
    private func label(_ side: Side) -> some View {
        VoteButtonLabel(
            item: self.item(side),
            showsCounts: self.showsCounts,
            nodsIcon: self.action != nil && self.highlight == .only(side) && !self.reduceMotion,
            // 엄지가 접히는 손목 쪽을 축으로 끄덕인다.
            nodAnchor: side == .left ? Constant.Layout.leftNodAnchor : Constant.Layout.rightNodAnchor,
            textColor: self.textColor(side),
            iconColor: self.iconColor(side)
        )
        .frame(maxWidth: .infinity)
        .frame(height: Constant.Layout.height)
        .background {
            RoundedRectangle(cornerRadius: .r8)
                .voteTint(self.background(side))
        }
        .contentShape(.rect(cornerRadius: .r8))
        .transaction { $0.animation = nil }
    }

    /// 톤의 색으로 그리는지. 아니면 회색이다.
    private func isColored(_ side: Side) -> Bool {
        self.highlight == .both || self.highlight == .only(side)
    }

    /// 글자색.
    private func textColor(_ side: Side) -> Color {
        guard self.isColored(side) else { return .textIconTertiary }

        return switch self.item(side).tone {
        case .green: .brand700
        case .red: .textIconDanger
        }
    }

    /// 아이콘 색.
    private func iconColor(_ side: Side) -> Color {
        guard self.isColored(side) else { return .textIconTertiary }

        return switch self.item(side).tone {
        case .green: .brand500
        case .red: .textIconDanger
        }
    }

    /// 배경색.
    private func background(_ side: Side) -> Color {
        guard self.isColored(side) else { return .bgSecondary }

        return switch self.item(side).tone {
        case .green: .brand100
        case .red: .bgDangerSubtle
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

// MARK: - VoteButtonGroup.Snapshot

private extension VoteButtonGroup {

    /// 애니메이션 기준 값.
    struct Snapshot: Equatable {

        /// 왼쪽 숫자.
        let left: Int

        /// 오른쪽 숫자.
        let right: Int

        /// 톤의 색으로 그릴 쪽.
        let highlight: Highlight

        /// 득표 수를 보여 주는지.
        let showsCounts: Bool
    }
}

// MARK: - VoteButtonLabel

/// 투표 버튼 하나의 아이콘, 글자, 득표 수. 글자와 득표 수를 늘 함께 두고 투명도와 위치로 바꿔 보여 준다.
private struct VoteButtonLabel: View {

    /// 버튼에 보여 줄 값.
    let item: VoteButtonGroup.Item

    /// 득표 수를 보여 주는지.
    let showsCounts: Bool

    /// 아이콘이 끄덕일 상태인지. `true`로 바뀌는 순간 한 번 끄덕인다.
    let nodsIcon: Bool

    /// 아이콘이 끄덕일 때의 축.
    let nodAnchor: UnitPoint

    /// 글자색.
    let textColor: Color

    /// 아이콘 색.
    let iconColor: Color

    /// 마지막으로 보여 준 득표 수. 보여 준 적이 없으면 `nil`이다.
    @State private var lastShownCount: Int?

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 글자를 보여 주는지. 득표 수가 보이면 아이콘이 있는 버튼은 글자 대신 득표 수만 보여 준다.
    private var showsTitle: Bool {
        !self.showsCounts || self.item.icon == nil
    }

    /// 위아래로 움직이는 거리. 동작 줄이기가 켜져 있으면 움직이지 않는다.
    private var slideDistance: CGFloat {
        self.reduceMotion ? 0 : Constant.Layout.slideDistance
    }

    var body: some View {
        HStack(spacing: .s4) {
            if let icon = self.item.icon {
                self.iconView(icon)
            }
            VoteTextLayout(
                countProgress: self.showsCounts ? 1 : 0,
                replacesTitle: self.item.icon != nil,
                spacing: Space.s4.rawValue
            ) {
                self.title
                self.count
            }
            .dsAnimation(.voteResize, value: self.showsCounts)
            .voteTint(self.textColor)
        }
        .typography(.caption1, weight: .semibold)
        .lineLimit(1)
        .fixedSize()
    }

    /// 글자. 득표 수가 나타나면 바로 위로 빠지고, 득표 수를 숨기면 숫자가 빠진 뒤 돌아온다.
    private var title: some View {
        let delay = self.showsTitle ? Constant.Animation.enterDelay : 0
        return Text(self.item.title)
            .animation(Motion.voteTitleFade.animation.delay(delay)) {
                $0.opacity(self.showsTitle ? 1 : 0)
            }
            .animation(Motion.voteTitleSlide.animation.delay(delay)) {
                $0.modifier(VoteSlideEffect(offsetY: self.showsTitle ? 0 : -self.slideDistance))
            }
    }

    /// 득표 수. 글자가 빠지기 시작한 뒤 아래에서 올라온다.
    private var count: some View {
        let fade = self.showsCounts
            ? Motion.voteCountFade.animation.delay(Constant.Animation.enterDelay)
            : Motion.voteTitleFade.animation
        let slide = self.showsCounts
            ? Motion.voteCountSlide.animation.delay(Constant.Animation.enterDelay)
            : Motion.voteTitleSlide.animation
        // 숨기는 순간 숫자도 함께 바뀔 수 있다. 사라지는 동안에는 보이던 숫자를 그대로 둔다.
        let shownCount = self.showsCounts ? self.item.count : self.lastShownCount ?? self.item.count
        // 숫자가 바뀔 때 이전 숫자와 겹쳐 보이지 않게 `contentTransition`을 끈다.
        return Text(shownCount, format: .number)
            .contentTransition(.identity)
            .animation(fade) { $0.opacity(self.showsCounts ? 1 : 0) }
            .animation(slide) {
                $0.modifier(VoteSlideEffect(offsetY: self.showsCounts ? 0 : self.slideDistance))
            }
            .onChange(of: self.showsCounts ? self.item.count : nil, initial: true) { _, count in
                guard let count else { return }

                self.lastShownCount = count
            }
    }

    /// 아이콘. 이쪽만 강조되는 순간 한 번 끄덕인다.
    private func iconView(_ icon: Icon) -> some View {
        // 강조가 풀릴 때도 trigger가 바뀌므로, 그때는 제자리에 머물게 한다.
        let peak = self.nodsIcon ? Constant.Animation.nodPeak : 0
        return IconView(icon, size: .s20)
            .voteTint(self.iconColor)
            .keyframeAnimator(initialValue: 0.0, trigger: self.nodsIcon) { content, progress in
                content
                    .scaleEffect(1 + Constant.Layout.nodScale * progress, anchor: self.nodAnchor)
                    .rotationEffect(.degrees(Constant.Layout.nodDegrees * progress), anchor: self.nodAnchor)
            } keyframes: { _ in
                LinearKeyframe(
                    peak,
                    duration: Constant.Animation.nodRiseDuration,
                    timingCurve: Constant.Animation.nodCurve
                )
                LinearKeyframe(
                    0,
                    duration: Constant.Animation.nodFallDuration,
                    timingCurve: Constant.Animation.nodCurve
                )
            }
    }
}

// MARK: - VoteTintModifier

/// 투표 버튼의 색을 `voteTint` 시간으로 바꾸는 모디파이어.
private struct VoteTintModifier: ViewModifier {

    /// 칠할 색.
    let color: Color

    /// 색 토큰을 실제 색으로 바꿀 때 쓰는 환경 값.
    @Environment(\.self) private var environment

    func body(content: Content) -> some View {
        content.animation(Motion.voteTint.animation) {
            $0.modifier(VoteTintEffect(color: self.color.resolve(in: self.environment)))
        }
    }
}

private extension View {

    /// 전경색을 칠하고, 색이 바뀌면 `voteTint` 시간으로 잇는다.
    func voteTint(_ color: Color) -> some View {
        modifier(VoteTintModifier(color: color))
    }
}

// MARK: - VoteTintEffect

/// 바뀌는 중간 색을 매 프레임 직접 칠하는 효과. `foregroundStyle`에만 맡기면 색이 너비 애니메이션의 시간을 따라간다.
private struct VoteTintEffect: ViewModifier, Animatable {

    /// 지금 색.
    var color: Color.Resolved

    var animatableData: Color.Resolved.AnimatableData {
        get { self.color.animatableData }
        set { self.color.animatableData = newValue }
    }

    func body(content: Content) -> some View {
        content.foregroundStyle(Color(self.color))
    }
}

// MARK: - VoteSlideEffect

/// 글자를 위아래로 옮기는 효과. `offset`은 버튼 너비 애니메이션에 합쳐져 자기 시간을 잃으므로 따로 둔다.
private struct VoteSlideEffect: GeometryEffect {

    /// 아래로 옮기는 거리.
    var offsetY: CGFloat

    var animatableData: CGFloat {
        get { self.offsetY }
        set { self.offsetY = newValue }
    }

    func effectValue(size _: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: 0, y: self.offsetY))
    }
}

// MARK: - VotePairLayout

/// 두 버튼을 나란히 놓는 레이아웃. 왼쪽 너비 하나로 두 버튼을 함께 놓아 사이의 틈이 늘 같다.
private struct VotePairLayout: Layout {

    /// 왼쪽 버튼의 너비.
    var leftWidth: CGFloat

    /// 두 버튼 사이의 틈.
    let gap: CGFloat

    var animatableData: CGFloat {
        get { self.leftWidth }
        set { self.leftWidth = newValue }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews _: Subviews, cache _: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        guard let left = subviews.first, let right = subviews.last else { return }

        let rightWidth = max(bounds.width - self.leftWidth - self.gap, 0)
        left.place(at: bounds.origin, proposal: ProposedViewSize(width: self.leftWidth, height: bounds.height))
        right.place(
            at: CGPoint(x: bounds.maxX - rightWidth, y: bounds.minY),
            proposal: ProposedViewSize(width: rightWidth, height: bounds.height)
        )
    }
}

// MARK: - VoteTextLayout

/// 글자와 득표 수를 놓는 레이아웃. 보이는 것만 너비에 넣고, 바뀌는 동안에는 두 너비 사이를 잇는다.
private struct VoteTextLayout: Layout {

    /// 득표 수를 보여 주는 정도. 글자만 보이면 0, 득표 수가 다 보이면 1이다.
    var countProgress: CGFloat

    /// 득표 수가 글자 자리에 대신 들어가는지. 아니면 글자 뒤에 붙는다.
    let replacesTitle: Bool

    /// 글자와 득표 수가 함께 보일 때의 간격.
    let spacing: CGFloat

    var animatableData: CGFloat {
        get { self.countProgress }
        set { self.countProgress = newValue }
    }

    func sizeThatFits(proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        guard let title = subviews.first?.sizeThatFits(.unspecified),
              let count = subviews.last?.sizeThatFits(.unspecified)
        else { return .zero }

        let resultWidth = self.countX(titleWidth: title.width) + count.width
        return CGSize(
            width: title.width + (resultWidth - title.width) * self.countProgress,
            height: max(title.height, count.height)
        )
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        guard let title = subviews.first, let count = subviews.last else { return }

        let countX = self.countX(titleWidth: title.sizeThatFits(.unspecified).width)
        title.place(at: CGPoint(x: bounds.minX, y: bounds.midY), anchor: .leading, proposal: .unspecified)
        count.place(at: CGPoint(x: bounds.minX + countX, y: bounds.midY), anchor: .leading, proposal: .unspecified)
    }

    /// 득표 수가 시작하는 가로 위치.
    private func countX(titleWidth: CGFloat) -> CGFloat {
        self.replacesTitle ? 0 : titleWidth + self.spacing
    }
}

// MARK: - VoteButtonStyle

/// 투표 버튼을 누르는 동안 살짝 줄이는 스타일. 동작 줄이기가 켜져 있으면 줄이지 않는다.
private struct VoteButtonStyle: ButtonStyle {

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        let isShrunk = configuration.isPressed && !self.reduceMotion
        // 손을 떼는 순간 시작하는 투표 전환과 섞이지 않게 크기에만 애니메이션을 건다.
        configuration.label
            .animation(Motion.pressOut.animation) { $0.scaleEffect(isShrunk ? Constant.Layout.pressedScale : 1) }
    }
}

// MARK: - Constant

/// 투표 버튼의 크기, 움직이는 거리와 시간.
private enum Constant {

    enum Layout {

        static let height: CGFloat = 44
        static let gap: CGFloat = Space.s4.rawValue
        static let iconMinWidth: CGFloat = 80
        static let textMinWidth: CGFloat = 68

        static let slideDistance: CGFloat = 8
        static let pressedScale: CGFloat = 0.97

        static let leftNodAnchor = UnitPoint(x: 0.2, y: 0.8)
        static let rightNodAnchor = UnitPoint(x: 0.8, y: 0.2)
        static let nodDegrees = -14.0
        static let nodScale = 0.12
    }

    enum Animation {

        static let enterDelay = 0.11

        static let nodPeak = 1.0
        static let nodRiseDuration = 0.168
        static let nodFallDuration = 0.312
        static let nodCurve = UnitCurve.bezier(
            startControlPoint: UnitPoint(x: 0.3, y: 0),
            endControlPoint: UnitPoint(x: 0.2, y: 1)
        )
    }
}

#Preview {
    VStack(spacing: .s16) {
        VoteButtonGroup(
            left: .init(title: "사", icon: .likeFill, count: 3),
            right: .init(title: "사지마", icon: .dislikeFill, count: 1, tone: .red),
            highlight: .only(.right),
            showsCounts: true
        ) { _ in }
        VoteButtonGroup(
            left: .init(title: "A", count: 1),
            right: .init(title: "B", count: 3),
            highlight: .both,
            showsCounts: false
        ) { _ in }
        VoteButtonGroup(
            left: .init(title: "A", count: 1),
            right: .init(title: "B", count: 4),
            highlight: .only(.right),
            showsCounts: true
        )
    }
    .padding(.s20)
}
