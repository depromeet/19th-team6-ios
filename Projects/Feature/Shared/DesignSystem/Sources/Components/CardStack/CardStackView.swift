import SwiftUI
import UIKit

// MARK: - CardStackView

/// Figma `vote_deck`. 카드를 한 장씩 좌우로 넘겨 보는 스택.
///
/// `index`는 맨 앞 카드의 인덱스다. 사용자가 넘기면 스택이 바꾸고, 바깥에서 바꾸면 그 카드가 맨 앞에 온다.
/// `card`는 인덱스를 받아 그 자리의 카드를 돌려준다. `nil`을 돌려준 자리는 카드가 없는 것으로 보고, 그쪽으로는 넘기지 않는다.
///
/// 끝에서 멈추려면 범위 밖에서 `nil`을 돌려준다.
///
/// ```swift
/// CardStackView(index: $index) { index -> VoteCard? in
///     guard items.indices.contains(index) else { return nil }
///     return VoteCard(item: items[index])
/// }
/// ```
///
/// 루프하려면 `loopedIndex(_:)`(FoundationExtension)로 `index`를 배열 안으로 돌린다. `index`는 음수도 될 수 있다.
///
/// ```swift
/// CardStackView(index: $index) { index -> VoteCard? in
///     guard let i = items.loopedIndex(index) else { return nil }
///     return VoteCard(item: items[i])
/// }
/// ```
///
/// 유의사항
/// - 흰 배경, 모서리, 그림자는 스택이 씌운다. `card`에는 속 내용만 그린다.
/// - 스택 높이는 맨 앞 카드 높이에 뒤 카드 2장이 아래로 삐져나오는 만큼을 더한 값이다. 뒤에 남은 카드가 적어도 높이는 같다.
/// - 가로로 끄는 것만 가져가므로 세로 `ScrollView` 안에 넣어도 스크롤이 막히지 않는다.
/// - 루프할 때 카드가 3장 이하면 같은 카드가 앞과 뒤에 겹쳐 보인다.
public struct CardStackView<Content: View>: View {

    /// 맨 앞 카드의 인덱스. 음수도 되고 범위가 없다. 실제 데이터의 몇 번째인지로 바꾸는 건 쓰는 쪽이 한다.
    @Binding private var index: Int

    /// 인덱스 자리의 카드 속 내용. 그 자리에 카드가 없으면 `nil`.
    private let card: (Int) -> Content?

    /// 손가락을 따라 맨 앞 카드가 움직인 가로 거리. 손을 떼면 0으로 돌아간다.
    @State private var dragTranslation: CGFloat = 0

    /// 스택 너비. 맨 앞 카드가 다 빠지는 드래그 거리를 정한다.
    @State private var stackWidth: CGFloat = 0

    /// 그리고 있는 카드들의 내용 높이. 인덱스로 찾는다.
    @State private var cardHeights: [Int: CGFloat] = [:]

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 인덱스 바인딩과 카드 내용 클로저로 스택을 만든다.
    public init(index: Binding<Int>, card: @escaping (Int) -> Content?) {
        self._index = index
        self.card = card
    }

    public var body: some View {
        let progress = self.travel > 0 ? -self.dragTranslation / self.travel : 0

        ZStack(alignment: .top) {
            ForEach(self.slotIndices, id: \.self) { slotIndex in
                if let content = self.card(slotIndex) {
                    self.slot(content, at: slotIndex, depth: CGFloat(slotIndex - self.index) - progress)
                }
            }
        }
        .padding(.bottom, self.bottomPeek)
        .contentShape(.rect)
        .gesture(HorizontalPanGesture(
            onChange: { translation in
                self.dragTranslation = self.allowedTranslation(translation)
            },
            onEnd: { translation, velocity in
                self.settle(translation: translation, velocity: velocity)
            }
        ))
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { width in
            self.stackWidth = width
        }
        .onPreferenceChange(CardHeightsKey.self) { heights in
            self.cardHeights = heights
        }
    }
}

// MARK: - Layout

private extension CardStackView {

    /// 그릴 카드의 인덱스들. 왼쪽 밖의 이전 카드부터, 넘기는 중에 새로 드러날 맨 뒤 카드까지.
    var slotIndices: [Int] {
        Array((self.index - 1) ... (self.index + Constant.Layout.backCardCount + 1))
    }

    /// 맨 앞 카드가 다 빠지는 데 필요한 드래그 거리.
    var travel: CGFloat {
        self.stackWidth + Constant.Layout.exitSpacing
    }

    /// 맨 앞 카드의 높이. 뒤 카드들이 이 높이에 맞춰 바닥이 삐져나온다.
    var frontHeight: CGFloat {
        self.cardHeights[self.index] ?? 0
    }

    /// 뒤 카드가 삐져나오는 만큼 스택 아래에 남기는 높이. 뒤에 남은 카드 수와 상관없이 가장 깊은 뒤 카드 기준이라 스택 높이가 바뀌지 않는다.
    var bottomPeek: CGFloat {
        Constant.Layout.backPeeks[Constant.Layout.backCardCount]
    }

    /// 카드 한 장. `depth`는 맨 앞에서 몇 장 뒤인지이고, 넘기는 중에는 소수가 된다. 음수면 왼쪽 밖으로 빠진 정도다.
    func slot(_ content: Content, at slotIndex: Int, depth: CGFloat) -> some View {
        let isFront = slotIndex == self.index

        return content
            .frame(maxWidth: .infinity)
            .background(.bgWt)
            .clipShape(.rect(cornerRadius: .r24))
            .shadow(
                color: .black.opacity(Constant.Layout.shadowOpacity),
                radius: Constant.Layout.shadowRadius,
                y: Constant.Layout.shadowY
            )
            .background {
                GeometryReader { proxy in
                    Color.clear.preference(key: CardHeightsKey.self, value: [slotIndex: proxy.size.height])
                }
            }
            // 뒤 카드는 맨 앞 카드 높이로 자리를 잡는다. 내용이 더 길어도 스택 높이를 늘리지 않는다.
            .frame(height: isFront ? nil : self.frontHeight, alignment: .top)
            .modifier(StackDepthEffect(depth: depth, stackWidth: self.stackWidth))
    }
}

// MARK: - CardHeightsKey

/// 그리고 있는 카드들이 자기 내용 높이를 인덱스와 함께 스택에 올려 보낸다.
private struct CardHeightsKey: PreferenceKey {

    static let defaultValue: [Int: CGFloat] = [:]

    static func reduce(value: inout [Int: CGFloat], nextValue: () -> [Int: CGFloat]) {
        value.merge(nextValue()) { $1 }
    }
}

// MARK: - StackDepthEffect

/// 깊이 하나로 카드의 크기, 위치, 투명도, 앞뒤 순서를 정한다.
/// 애니메이션은 깊이만 보간하고, 나머지는 프레임마다 깊이에서 다시 계산한다.
private struct StackDepthEffect: ViewModifier, Animatable {

    /// 맨 앞에서 몇 장 뒤인지. 넘기는 중에는 소수가 되고, 음수면 왼쪽 밖으로 빠진 정도다.
    var depth: CGFloat

    /// 스택 너비. 뒤 카드를 줄이는 비율을 정한다.
    let stackWidth: CGFloat

    var animatableData: CGFloat {
        get { self.depth }
        set { self.depth = newValue }
    }

    func body(content: Content) -> some View {
        let level = max(self.depth, 0)
        let exit = min(max(-self.depth, 0), 1)
        let inset = Self.interpolate(level, stops: Constant.Layout.backInsets)
        let scale = self.stackWidth > 0 ? 1 - inset * 2 / self.stackWidth : 1
        let backOpacity = min(max(CGFloat(Constant.Layout.backCardCount) + 1 - level, 0), 1)
        let fadeStart = Constant.Layout.exitFadeStart
        let exitOpacity = 1 - min(max((exit - fadeStart) / (1 - fadeStart), 0), 1)

        // 깊을수록 바닥을 기준으로 줄이고 아래로 내려서 바닥만 삐져나오게 한다.
        // 보이는 장수보다 깊은 카드는 숨기고, 넘기는 중에 한 칸 올라오면서 나타난다.
        // 왼쪽으로 빠지는 카드는 카드 아래 먼 점을 중심으로 돌아 원호를 그리고, 거의 다 빠졌을 때부터 투명해진다.
        // 같은 원호를 거슬러 들어오는 카드는 조금만 들어와도 다 보인다.
        content
            .scaleEffect(scale, anchor: .bottom)
            .offset(y: Self.interpolate(level, stops: Constant.Layout.backPeeks))
            .rotationEffect(
                .degrees(-Constant.Layout.exitAngle * exit),
                anchor: UnitPoint(x: 0.5, y: Constant.Layout.exitPivotY)
            )
            .opacity(backOpacity * exitOpacity)
            .zIndex(-self.depth)
    }

    /// 깊이 0, 1, 2…에 해당하는 값들 사이를 선형으로 잇는다. 범위 밖은 끝 값이다.
    private static func interpolate(_ level: CGFloat, stops: [CGFloat]) -> CGFloat {
        let clamped = min(max(level, 0), CGFloat(stops.count - 1))
        let lower = Int(clamped.rounded(.down))
        let upper = min(lower + 1, stops.count - 1)
        let fraction = clamped - CGFloat(lower)
        return stops[lower] + (stops[upper] - stops[lower]) * fraction
    }
}

// MARK: - Gesture

private extension CardStackView {

    /// 손을 뗐을 때 넘길지 정하고, 넘기든 아니든 맨 앞 카드를 제자리로 맞춘다.
    func settle(translation: CGFloat, velocity: CGFloat) {
        let step = self.step(translation: translation, velocity: velocity)
        let animation = step == nil ? Constant.Animation.cancel : Constant.Animation.commit

        withAnimation(self.reduceMotion ? nil : animation) {
            if let step {
                self.index += step
            }
            self.dragTranslation = 0
        }
    }

    /// 드래그 거리 중 실제로 카드를 움직일 거리. 그쪽에 카드가 없으면 움직이지 않는다.
    func allowedTranslation(_ width: CGFloat) -> CGFloat {
        if width < 0, !self.hasCard(at: self.index + 1) {
            return 0
        }
        if width > 0, !self.hasCard(at: self.index - 1) {
            return 0
        }
        return width
    }

    /// 손을 뗐을 때 넘길 방향. 충분히 밀었거나 빠르게 튕겼으면 다음(+1) 또는 이전(-1), 아니면 `nil`.
    func step(translation: CGFloat, velocity: CGFloat) -> Int? {
        let threshold = self.stackWidth * Constant.Layout.commitRatio
        let flickVelocity = Constant.Layout.flickVelocity

        if translation < -threshold || velocity < -flickVelocity, self.hasCard(at: self.index + 1) {
            return 1
        }
        if translation > threshold || velocity > flickVelocity, self.hasCard(at: self.index - 1) {
            return -1
        }
        return nil
    }

    /// 인덱스 자리에 카드가 있는지.
    func hasCard(at index: Int) -> Bool {
        self.card(index) != nil
    }
}

// MARK: - HorizontalPanGesture

/// 가로로 시작한 드래그만 잡는 팬 제스처. 세로로 시작하면 시작하지 않아서 바깥 스크롤이 그대로 움직인다.
private struct HorizontalPanGesture: UIGestureRecognizerRepresentable {

    /// 드래그 중 가로 이동 거리가 바뀔 때.
    let onChange: (CGFloat) -> Void

    /// 손을 뗐거나 제스처가 취소됐을 때. 가로 이동 거리와 가로 속도(pt/s)를 넘긴다. 취소면 둘 다 0이다.
    let onEnd: (CGFloat, CGFloat) -> Void

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let recognizer = UIPanGestureRecognizer()
        recognizer.delegate = context.coordinator
        return recognizer
    }

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator {
        Coordinator()
    }

    func handleUIGestureRecognizerAction(_ recognizer: UIPanGestureRecognizer, context: Context) {
        let translation = recognizer.translation(in: recognizer.view).x

        switch recognizer.state {
        case .began, .changed:
            self.onChange(translation)
        case .ended:
            self.onEnd(translation, recognizer.velocity(in: recognizer.view).x)
        case .cancelled, .failed:
            self.onEnd(0, 0)
        case .possible:
            break
        @unknown default:
            break
        }
    }

    /// 시작 방향을 보고 제스처를 시작할지 정한다.
    final class Coordinator: NSObject, UIGestureRecognizerDelegate {

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let pan = gestureRecognizer as? UIPanGestureRecognizer else { return true }
            let velocity = pan.velocity(in: pan.view)
            return abs(velocity.x) > abs(velocity.y)
        }
    }
}

// MARK: - Constant

/// 카드 스택의 Figma 값과 넘기기 동작 값.
private enum Constant {

    enum Layout {

        static let backCardCount = 2
        static let backInsets: [CGFloat] = [0, 16, 28]
        static let backPeeks: [CGFloat] = [0, 6, 12]

        static let shadowOpacity: Double = 0.08
        static let shadowRadius: CGFloat = 2.5
        static let shadowY: CGFloat = 4

        static let exitSpacing: CGFloat = 64
        static let exitAngle: Double = 20
        static let exitPivotY: CGFloat = 5
        static let exitFadeStart: CGFloat = 0.8
        static let commitRatio: CGFloat = 0.25
        static let flickVelocity: CGFloat = 450
    }

    enum Animation {

        static let commit: SwiftUI.Animation = .timingCurve(0.2, 0.8, 0.2, 1, duration: 0.3)
        static let cancel: SwiftUI.Animation = .timingCurve(0.3, 0.7, 0.4, 1, duration: 0.24)
    }
}

#Preview {
    @Previewable @State var index = 0
    let colors: [Color] = [.brand100, .bgSecondary, .brand50]

    CardStackView(index: $index) { index in
        (colors.indices.contains(index) ? colors[index] : nil).map { color in
            Text("카드 \(index + 1)")
                .typography(.body2, weight: .semibold)
                .frame(maxWidth: .infinity, minHeight: 240)
                .background(color)
        }
    }
    .padding(.s16)
}
