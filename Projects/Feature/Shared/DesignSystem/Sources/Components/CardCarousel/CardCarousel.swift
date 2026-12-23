import SwiftUI

// MARK: - CardCarousel

/// Figma `vote_carousel`. 가운데 카드만 또렷하게 두고, 양옆 카드는 흐리게 보여 주며 좌우로 넘기는 캐러셀.
///
/// `cards`와 지금 카드의 `index`만 넘기면 된다. 너비에 따라 또렷한 카드 수, 끝과 처음의 연결, 페이지 점은 캐러셀이 정한다.
/// `index`는 항상 `cards` 안의 인덱스다. 또렷한 카드가 두 장이면 그중 왼쪽 카드를 가리킨다.
/// 사용자가 넘기면 캐러셀이 바꾸고, 바깥에서 바꾸면 그 카드로 이동한다.
///
/// ```swift
/// CardCarousel(posts, index: $index) { post in
///     PostCard(post: post)
/// }
/// ```
///
/// 유의사항
/// - 카드 너비, 흰 배경, 모서리, 테두리, 그림자는 캐러셀이 씌운다. `content`에는 속 내용만 그린다.
/// - 카드 높이는 `content`가 정한다. 카드마다 높이를 같게 맞춘다.
/// - 양옆 카드가 화면 끝까지 보이도록 가로 여백 없이 놓는다.
/// - 옆 카드 안의 버튼은 눌리지 않는다. 옆 카드를 누르면 그쪽으로 넘어간다.
public struct CardCarousel<Card, Content: View>: View {

    /// 넘겨 볼 카드의 데이터.
    private let cards: [Card]

    /// 지금 카드의 인덱스.
    @Binding private var index: Int

    /// 카드 하나의 속 내용.
    private let content: (Card) -> Content

    /// 스크롤이 맞춰 선 자리. 끝과 처음이 이어지면 같은 카드가 여러 자리에 놓이고, 카드 수로 나눈 나머지가 인덱스다.
    @State private var slot: Int?

    /// 캐러셀 너비. 또렷한 카드 수를 정한다.
    @State private var width: CGFloat = 0

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 카드 데이터, 지금 카드의 인덱스, 카드 속 내용으로 캐러셀을 만든다.
    public init(_ cards: [Card], index: Binding<Int>, @ViewBuilder content: @escaping (Card) -> Content) {
        self.cards = cards
        self._index = index
        self.content = content
    }

    public var body: some View {
        VStack(spacing: self.focusCount == 2 ? Constant.pairPageControlSpacing : Constant.pageControlSpacing) {
            self.pager

            if self.canMove {
                self.pageControl
            }
        }
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { width in
            self.width = width
        }
        .onChange(of: self.slot) { _, slot in
            guard let slot, !self.cards.isEmpty else { return }

            self.index = slot % self.cards.count
        }
        .onChange(of: self.index) { old, new in
            // 바깥에서 바꾼 값일 때만 스크롤한다.
            guard let slot, self.cards.indices.contains(new), slot % self.cards.count != new else { return }

            self.move(by: new - old)
        }
        .onChange(of: self.cards.count, initial: true) {
            self.index = min(max(self.index, 0), max(self.cards.count - 1, 0))
            self.slot = self.firstLap * self.cards.count + self.index
        }
    }

    /// 카드를 가로로 늘어놓고 한 장씩 넘기는 스크롤.
    private var pager: some View {
        ScrollView(.horizontal) {
            LazyHStack(alignment: .top, spacing: self.spacing) {
                ForEach(0 ..< self.lapCount * self.cards.count, id: \.self) { slot in
                    self.card(at: slot)
                        .zIndex(slot == self.slot ? 1 : 0)
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, self.sideMargin, for: .scrollContent)
        .scrollPosition(id: self.$slot)
        .scrollTargetBehavior(.viewAligned(limitBehavior: .alwaysByOne))
        .scrollIndicators(.hidden)
        .scrollDisabled(!self.canMove)
        .scrollClipDisabled()
        // 또렷한 카드 수가 바뀌면 간격도 바뀐다. 예전 간격의 스크롤 위치가 남지 않게 지금 카드에서 새로 시작한다.
        .id(self.focusCount)
        .mask {
            self.edgeMask
        }
    }

    /// 옆 카드가 듀오의 오른쪽 상태 표시줄 같은 안전 영역에 닿기 전에 서서히 사라지게 하는 모양.
    /// 안전 영역이 없는 쪽은 화면 끝까지 보인다. 위아래 그림자와 내려앉은 옆 카드는 자르지 않는다.
    private var edgeMask: some View {
        GeometryReader { proxy in
            HStack(spacing: 0) {
                LinearGradient(colors: [.clear, .black], startPoint: .leading, endPoint: .trailing)
                    .frame(width: min(proxy.safeAreaInsets.leading, Constant.edgeFadeWidth))
                Rectangle()
                LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing)
                    .frame(width: min(proxy.safeAreaInsets.trailing, Constant.edgeFadeWidth))
            }
        }
        .padding(.vertical, -Constant.verticalOverflow)
    }

    /// 자리에 놓인 카드 한 장. 또렷한 자리를 벗어날수록 내려앉고 흐려진다.
    private func card(at slot: Int) -> some View {
        let focusCount = self.focusCount
        let step = Constant.cardWidth + self.spacing
        let distance = slot - (self.slot ?? 0)
        let isFocused = (0 ..< focusCount).contains(distance)

        return self.content(self.cards[slot % self.cards.count])
            .frame(width: Constant.cardWidth)
            .background(.bgWt)
            .clipShape(.rect(cornerRadius: .r20))
            .overlay {
                RoundedRectangle(cornerRadius: .r20)
                    .strokeBorder(.bgTertiary, lineWidth: Constant.borderWidth)
            }
            .allowsHitTesting(isFocused)
            .accessibilityHidden(!isFocused)
            .mask {
                // 옆 카드가 될수록 아래쪽부터 투명해진다.
                ZStack {
                    LinearGradient(
                        stops: [
                            .init(color: .black.opacity(Constant.sideTopOpacity), location: 0),
                            .init(color: .clear, location: Constant.sideFadeEnd)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    Rectangle()
                        .visualEffect { content, proxy in
                            content.opacity(1 - proxy.dimming(focusCount: focusCount, step: step))
                        }
                }
            }
            .background {
                RoundedRectangle(cornerRadius: .r20)
                    .fill(.bgWt)
                    .shadow(
                        color: .black.opacity(Constant.shadowOpacity),
                        radius: Constant.shadowRadius,
                        y: Constant.shadowY
                    )
                    .visualEffect { content, proxy in
                        content.opacity(1 - proxy.dimming(focusCount: focusCount, step: step))
                    }
            }
            .contentShape(.rect(cornerRadius: .r20))
            .onTapGesture {
                guard !isFocused else { return }

                self.move(by: distance < 0 ? -1 : 1)
            }
            .visualEffect { content, proxy in
                let dimming = proxy.dimming(focusCount: focusCount, step: step)
                return content
                    .blur(radius: Constant.sideBlurRadius * dimming)
                    .offset(y: Constant.sideDrop * dimming)
            }
    }

    /// 페이지 점. VoiceOver에서는 쓸어 올리고 내려 카드를 넘긴다.
    private var pageControl: some View {
        PageControl(pageCount: self.cards.count, currentIndex: self.index)
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment:
                    self.move(by: 1)
                case .decrement:
                    self.move(by: -1)
                @unknown default:
                    break
                }
            }
    }
}

// MARK: - 배치

private extension CardCarousel {

    /// 한 번에 또렷하게 보이는 카드 수. 너비에 두 장이 들어가면 2, 아니면 1이다.
    var focusCount: Int {
        let pairWidth = Constant.cardWidth * 2 + Constant.pairSpacing
        return self.cards.count > 1 && self.width >= pairWidth ? 2 : 1
    }

    /// 넘길 카드가 있는지. 모든 카드가 이미 또렷하면 `false`다.
    var canMove: Bool {
        self.cards.count > self.focusCount
    }

    /// 카드 사이 간격. 한 장이 또렷할 땐 음수라 옆 카드가 뒤로 조금 들어간다.
    var spacing: CGFloat {
        self.focusCount == 2 ? Constant.pairSpacing : Constant.overlapSpacing
    }

    /// 또렷한 카드가 가운데에 서도록 양옆에 두는 여백.
    var sideMargin: CGFloat {
        let focusWidth = Constant.cardWidth * CGFloat(self.focusCount) + self.spacing * CGFloat(self.focusCount - 1)
        return max((self.width - focusWidth) / 2, 0)
    }

    /// 카드 묶음을 되풀이해 늘어놓는 횟수. 세 장 이상이면 끝과 처음이 이어져 보일 만큼 되풀이한다.
    /// 두 장이면 옆 카드가 한쪽에만 있어야 해서 되풀이하지 않는다.
    var lapCount: Int {
        self.cards.count > 2 ? Constant.loopLapCount : 1
    }

    /// 처음 보여 줄 묶음의 순번. 양쪽으로 똑같이 넘길 수 있게 가운데에서 시작한다.
    var firstLap: Int {
        self.lapCount / 2
    }

    /// 카드를 `count`장 넘긴다. 그쪽에 카드가 없으면 그대로 둔다.
    func move(by count: Int) {
        guard let slot, (0 ..< self.lapCount * self.cards.count).contains(slot + count) else { return }

        withAnimation(Motion.cardSlide.animation(reduceMotion: self.reduceMotion)) {
            self.slot = slot + count
        }
    }
}

// MARK: - GeometryProxy + dimming

private extension GeometryProxy {

    /// 스크롤 가운데의 또렷한 자리를 벗어난 정도. 또렷한 자리면 0, 옆 카드 자리부터는 1이다.
    func dimming(focusCount: Int, step: CGFloat) -> CGFloat {
        guard let bounds = self.bounds(of: .scrollView(axis: .horizontal)) else { return 0 }

        let distance = abs(self.size.width / 2 - bounds.midX) / step
        return min(max(distance - CGFloat(focusCount - 1) / 2, 0), 1)
    }
}

// MARK: - Constant

/// 캐러셀의 Figma 값.
private enum Constant {

    static let cardWidth: CGFloat = 280
    static let overlapSpacing: CGFloat = -20
    static let pairSpacing: CGFloat = 16
    static let pageControlSpacing: CGFloat = 57
    static let pairPageControlSpacing: CGFloat = 16
    static let borderWidth: CGFloat = 1

    static let shadowOpacity: Double = 0.08
    static let shadowRadius: CGFloat = 8
    static let shadowY: CGFloat = 2

    static let sideDrop: CGFloat = 32
    static let sideBlurRadius: CGFloat = 4
    static let sideTopOpacity: Double = 0.9
    static let sideFadeEnd: CGFloat = 0.8

    static let edgeFadeWidth: CGFloat = 32
    static let verticalOverflow: CGFloat = 48

    static let loopLapCount = 1000
}

#Preview {
    @Previewable @State var index = 0
    let colors: [Color] = [.brand100, .bgSecondary, .brand200, .brand50]

    CardCarousel(colors, index: $index) { color in
        color.frame(height: 374)
    }
}
