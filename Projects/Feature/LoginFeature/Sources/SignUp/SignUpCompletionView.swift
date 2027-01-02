import SwiftUI

import DesignSystem

// MARK: - 가입 완료 전환

/// 가입 완료 장면에서 이름 입력 화면과 공유하는 전환 시각이다.
extension LoginMotion {

    /// 말풍선이 마지막 크기로 돌아오는 시각이다.
    static var signUpDuration: Double { 1.41 }

    /// 로그인과 같은 이동 곡선으로 종이를 내린다.
    var travel: CGFloat { self.mainProgress }
    /// 입력 본문과 헤더는 종이보다 빨리 사라진다.
    var contentOpacity: Double { 1 - self.fade(0.30 ... 0.52) }
    /// 다음 버튼은 새 버튼이 나타나기 전에 사라진다.
    var nextOpacity: Double { 1 - self.fade(0.30 ... 0.50) }
    /// 입력 화면 배경을 흰 종이로 바꾼다.
    var backgroundOpacity: Double { 1 - self.fade(0.30 ... 1.05) }
    /// 시작하기가 제자리에 도착했는지 나타낸다.
    var canStart: Bool { self.elapsed >= 1.25 }
}

// MARK: - SignUpCompletionView

/// 내려오는 종이가 캐릭터 하단을 덮도록 뒤에서부터 쌓는다.
struct SignUpCompletionView: View {

    /// 서버에 등록된 그룹 이름이다.
    let name: String
    /// 입력 화면과 동기화한 시간이다.
    let motion: LoginMotion
    /// 다음 화면은 가입을 시작한 쪽에서 정한다.
    let onComplete: () -> Void

    /// 화면 하단에 종이를 고정하고 폭과 높이 중 더 좁은 쪽에 그림을 맞춘다.
    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let scale = min(size.width / Layout.width, size.height / Layout.height)
            let top = size.height - Layout.bottom
            let paper = top - Layout.gap * scale

            ZStack(alignment: .topLeading) {
                Color.bgBk
                self.character(.ok, scale: scale)
                self.character(.stop, scale: scale)
                self.character(.thinking, scale: scale)
                self.character(.salkka, scale: scale)
                Image("paper", bundle: .module).resizable()
                    .frame(width: size.width, height: Layout.paperHeight * scale)
                    .overlay(alignment: .top) {
                        Color.bgWt.frame(height: size.height).offset(y: Layout.fill * scale)
                    }
                    .overlay { Color.bgPrimary.opacity(self.motion.backgroundOpacity).mask(Image(
                        "paper",
                        bundle: .module
                    ).resizable()) }
                    .offset(y: Layout.paperY * scale - Layout.distance * scale * (1 - self.motion.travel))
                Image("okBubble", bundle: .module).resizable()
                    .frame(width: Layout.bubbleWidth * scale, height: Layout.bubbleHeight * scale)
                    .scaleEffect(self.motion.bubbleScale(after: 1), anchor: UnitPoint(x: 0.39, y: 0.94))
                    .opacity(self.motion.bubbleOpacity(after: 1))
                    .offset(
                        x: (size.width - Layout.width * scale) / 2 + Layout.bubbleX * scale,
                        y: Layout.bubbleY * scale
                    )
            }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
            .offset(y: paper - Layout.paperY * scale)
            .background(Color.bgBk)
            .accessibilityHidden(true)
            Text("\(self.name)님,\n이제 같이 뭉쳐요!")
                .typography(.title2, weight: .semibold)
                .foregroundStyle(.textIconPrimaryWt)
                .multilineTextAlignment(.center)
                .lineLimit(2).minimumScaleFactor(0.7)
                .frame(width: size.width - Space.s32.rawValue)
                .position(x: size.width / 2, y: paper * Layout.titleY / Layout.paperY)
                .offset(y: Space.s16.rawValue * (1 - self.motion.move(0.75 ... 1.20)))
                .opacity(self.motion.fade(0.75 ... 1.10))
            Button("시작하기", action: self.onComplete)
                .buttonStyle(.ds(.primary))
                .frame(maxWidth: LoginButtons.maxWidth)
                .padding(.horizontal, .s16)
                .frame(width: size.width)
                .offset(y: top + Space.s16.rawValue * (1 - self.motion.fade(0.85 ... 1.25)))
                .opacity(self.motion.fade(0.85 ... 1.15))
                .allowsHitTesting(self.motion.canStart)
                .accessibilityHidden(!self.motion.canStart)
        }
        .clipped()
        .ignoresSafeArea()
    }

    /// 캐릭터마다 출발 시각을 다르게 하고 같은 거리만큼 올린다.
    private func character(_ item: RisingCharacter, scale: CGFloat) -> some View {
        let progress = self.motion.move(item.start ... (item.start + Layout.riseDuration))
        return Image(character: item.pose).resizable()
            .frame(width: item.width * scale, height: item.width * scale)
            .frame(maxWidth: .infinity)
            .offset(
                x: (item.x + item.width / 2 - Layout.width / 2) * scale,
                y: (item.y + Layout.rise * (1 - progress)) * scale
            )
    }
}

// MARK: - RisingCharacter

/// 완료 장면에서 올라오는 뭉치의 도착 위치와 출발 시각이다.
private struct RisingCharacter {

    /// 화면에 그릴 뭉치다.
    let pose: CharacterPose
    /// 시안에서 왼쪽 끝의 위치다.
    let x: CGFloat
    /// 시안에서 위쪽 끝의 위치다.
    let y: CGFloat
    /// 시안에서의 너비다. 높이도 같다.
    let width: CGFloat
    /// 출발 시각을 초로 나타낸다.
    let start: Double
}

// MARK: - Layout

/// 402 × 874 시안에서 종이와 말풍선의 위치다.
private enum Layout {

    static let width: CGFloat = 402
    static let height: CGFloat = 874
    static let bottom: CGFloat = 96
    static let gap: CGFloat = 60
    static let paperY: CGFloat = 718
    static let paperHeight: CGFloat = 322
    static let fill: CGFloat = 282
    static let distance: CGFloat = 760
    static let rise: CGFloat = 170
    static let riseDuration = 0.65
    static let titleY: CGFloat = 300
    static let bubbleWidth: CGFloat = 59
    static let bubbleHeight: CGFloat = 52
    static let bubbleX: CGFloat = 143
    static let bubbleY: CGFloat = 462
}

private extension RisingCharacter {

    /// 가운데 왼쪽에서 말풍선을 띄우는 뭉치다.
    static let ok = Self(pose: .ok, x: 84, y: 520, width: 156, start: 0.50)
    /// 가장 늦게 오른쪽에서 올라온다.
    static let stop = Self(pose: .stop, x: 249, y: 564, width: 176, start: 0.60)
    /// 가장 먼저 왼쪽 끝에서 올라온다.
    static let thinking = Self(pose: .thinkingOutlined, x: -34, y: 582, width: 182, start: 0.45)
    /// 가운데 오른쪽에서 맨 앞에 선다.
    static let salkka = Self(pose: .salkka, x: 157, y: 586, width: 186, start: 0.55)
}
