import SwiftUI

import DesignSystem

// MARK: - LoginArtwork

/// 스플래시는 화면 중앙에, 로그인 일러스트는 버튼 상단에 맞춘다.
struct LoginArtwork: View {

    /// 현재 프레임의 움직임을 계산한다.
    let time: LoginMotion
    /// 화면 전체 크기다.
    let size: CGSize
    /// 첫 번째 버튼의 최종 상단 위치다.
    let buttonTop: CGFloat

    /// 로그인 화면에서 일러스트가 버튼과 겹치지 않도록 배율을 정한다.
    private var scale: CGFloat { min(self.size.width / Layout.width, self.buttonTop / Layout.minimumTop) }
    /// 스플래시는 원본 비율을 유지한다.
    private var splashScale: CGFloat { min(self.size.width / Layout.width, self.size.height / Layout.height) }
    /// 가로 중앙을 기준으로 정렬한다.
    private var center: CGFloat { self.size.width / 2 }
    /// 로고의 도착 위치를 화면 높이에 맞춘다.
    private var logoY: CGFloat { self.buttonTop * Layout.logoY / Layout.buttonTop }

    /// 캐릭터 뒤에서부터 앞쪽 흰 배경과 말풍선 순서로 그린다.
    var body: some View {
        ZStack(alignment: .topLeading) {
            self.brand
            self.character(.stop)
            self.character(.thinking)
            self.character(.ok)
            self.character(.salkka)
            self.paper
            self.bubble(.thinking)
            self.bubble(.stop)
        }
        .frame(width: self.size.width, height: self.size.height, alignment: .topLeading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("사고뭉치, 같이 고민하며 기록하는 소셜 가계부")
    }

    /// 로고만 이동하고 슬로건은 제자리에서 나타난다.
    private var brand: some View {
        let p = self.time.mainProgress
        let startY = self.size.height / 2 + (Layout.logoStart - Layout.height / 2) * self.splashScale
        return Group {
            Text("같이 고민하며 기록하는 소셜 가계부")
                .typography(.body3, weight: .semibold)
                .foregroundStyle(Color.textIconTertiary)
                .position(x: self.center, y: self.logoY - Layout.copyGap * self.scale)
                .opacity(self.time.copyOpacity)
            BrandImage.wordmark.image
                .resizable()
                .scaledToFit()
                .frame(width: Layout.logoWidth * self.scale * p + Layout.startWidth * self.splashScale * (1 - p))
                .position(x: self.center, y: startY + (self.logoY - startY) * p)
        }
    }

    /// 종이가 아래에서 올라와 뭉치의 하단을 덮는다.
    private var paper: some View {
        let top = self.buttonTop - Layout.paperGap * self.scale
        return Image("paper", bundle: .module)
            .resizable()
            .frame(width: self.size.width, height: self.size.height - top)
            .offset(y: top + (self.size.height + Space.s8.rawValue - top) * (1 - self.time.mainProgress))
    }

    /// 각 뭉치의 중심과 크기, 기울기를 함께 보간한다.
    private func character(_ item: CharacterMotion) -> some View {
        let p = self.time.movement(after: item.delay)
        let start = CGPoint(x: self.center + (item.start.x - Layout.width / 2) * self.splashScale,
                            y: self.size.height / 2 + (item.start.y - Layout.height / 2) * self.splashScale)
        let end = self.position(item.end)
        return Image(character: item.pose)
            .fixedSize()
            .scaleEffect(self.scale * p + self.splashScale * item.ratio * (1 - p))
            .rotationEffect(.degrees(item.angle * (1 - p)))
            .position(x: start.x + (end.x - start.x) * p, y: start.y + (end.y - start.y) * p)
    }

    /// 원본의 꼬리 위치를 고정한 채 말풍선을 확대한다.
    private func bubble(_ item: Bubble) -> some View {
        Image(item.name, bundle: .module)
            .resizable()
            .frame(width: Layout.bubbleWidth * self.scale, height: Layout.bubbleHeight * self.scale)
            .scaleEffect(self.time.bubbleScale(after: item.delay), anchor: item.anchor)
            .opacity(self.time.bubbleOpacity(after: item.delay))
            .position(self.position(item.center))
    }

    /// 시안 좌표를 버튼 상단 기준의 화면 좌표로 옮긴다.
    private func position(_ point: CGPoint) -> CGPoint {
        CGPoint(x: self.center + (point.x - Layout.width / 2) * self.scale,
                y: self.buttonTop + (point.y - Layout.buttonTop) * self.scale)
    }
}

// MARK: - CharacterMotion

/// 뭉치의 시작 자세와 도착 위치를 담는다.
private struct CharacterMotion {

    /// 화면에 그릴 뭉치다.
    let pose: CharacterPose
    /// 출발 시각을 초로 나타낸다.
    let delay: Double
    /// 시작점이다.
    let start: CGPoint
    /// 도착점이다.
    let end: CGPoint
    /// 시작할 때의 기울기다.
    let angle: Double
    /// 도착 크기에 대한 시작 크기의 비율이다.
    let ratio: CGFloat
}

// MARK: - Bubble

/// 말풍선의 위치와 등장 시각을 담는다.
private struct Bubble {

    /// 에셋 이름이다.
    let name: String
    /// 등장 시각을 초로 나타낸다.
    let delay: Double
    /// 말풍선 중심이다.
    let center: CGPoint
    /// 꼬리 끝의 상대 위치다.
    let anchor: UnitPoint
}

// MARK: - Layout

/// Figma 전환 프레임의 기준 좌표다.
private enum Layout {

    static let width: CGFloat = 402
    static let height: CGFloat = 874
    static let buttonTop: CGFloat = 604
    static let minimumTop: CGFloat = 520
    static let paperGap: CGFloat = 52

    static let logoStart: CGFloat = 356.222
    static let logoY: CGFloat = 215.567
    static let logoWidth: CGFloat = 240
    static let startWidth: CGFloat = 256
    static let copyGap: CGFloat = 65.837

    static let bubbleWidth: CGFloat = 75
    static let bubbleHeight: CGFloat = 50
}

private extension CharacterMotion {

    /// 주황 뭉치가 먼저 움직인다.
    static let thinking = Self(
        pose: .thinkingOutlined,
        delay: 0.300,
        start: .init(x: 84, y: 499.606),
        end: .init(x: 47, y: 501),
        angle: -8,
        ratio: 100 / 178
    )
    /// 초록 뭉치가 뒤따른다.
    static let ok = Self(
        pose: .ok,
        delay: 0.334,
        start: .init(x: 166, y: 473.606),
        end: .init(x: 146, y: 544),
        angle: 4,
        ratio: 90 / 150
    )
    /// 검정 뭉치는 앞쪽에 놓인다.
    static let salkka = Self(
        pose: .salkka,
        delay: 0.368,
        start: .init(x: 246, y: 493.605),
        end: .init(x: 262, y: 518),
        angle: 5,
        ratio: 106 / 182
    )
    /// 보라 뭉치가 마지막으로 움직인다.
    static let stop = Self(
        pose: .stop,
        delay: 0.402,
        start: .init(x: 323, y: 473.606),
        end: .init(x: 351, y: 510),
        angle: 7,
        ratio: 98 / 172
    )
}

private extension Bubble {

    /// 왼쪽 말풍선이 먼저 튀어나온다.
    static let thinking = Self(
        name: "thinkingBubble",
        delay: 0.920,
        center: .init(x: 69.035, y: 380.514),
        anchor: .init(x: 0.66154, y: 0.91528)
    )
    /// 오른쪽 말풍선은 140ms 뒤에 등장한다.
    static let stop = Self(
        name: "stopBubble",
        delay: 1.060,
        center: .init(x: 335.255, y: 407.664),
        anchor: .init(x: 0.60454, y: 0.95278)
    )
}
