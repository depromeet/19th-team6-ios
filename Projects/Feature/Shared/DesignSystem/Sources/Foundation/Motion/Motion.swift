import SwiftUI

// MARK: - Motion

/// Figma 모션 가이드의 프리셋. 곡선은 Figma 개발 규칙 표의 cubic-bezier 값과 같다.
/// Feature는 곡선을 직접 쓰지 않고 `dsAnimation(_:value:)`이나 `animation(reduceMotion:)`을 쓴다.
public enum Motion: Sendable {

    /// 눌렀을 때 흐려짐. 80ms · ease-out.
    case pressIn

    /// 손을 뗐을 때 돌아옴. 160ms · ease-out.
    case pressOut

    /// 체크박스·라디오·스위치 전환. 150ms · ease-out.
    case toggle

    /// 세그먼트 선택 표시 이동. 250ms · ease-in-out.
    case slide

    /// 캐러셀 카드 넘기기. 520ms · 끝에서 천천히 멈추는 ease-out.
    case cardSlide

    /// 투표 버튼의 너비와 내용 위치가 바뀜. 480ms · 빠르게 나가 천천히 멈춘다.
    case voteResize

    /// 투표 버튼의 배경, 글자, 아이콘 색이 바뀜. 280ms · ease-out.
    case voteTint

    /// 투표 버튼에서 글자가 나타나고 사라지거나 숫자가 사라짐. 140ms · ease-out.
    case voteTitleFade

    /// `voteTitleFade`와 함께 위아래로 움직임. 320ms · `voteResize`와 같은 곡선.
    case voteTitleSlide

    /// 투표 버튼에 숫자가 나타남. 220ms · ease-out.
    case voteCountFade

    /// `voteCountFade`와 함께 아래에서 올라옴. 360ms · `voteResize`와 같은 곡선.
    case voteCountSlide

    /// 입력창처럼 영역이 늘어나고 줄어듦. 모든 변화가 함께 진행된다. 250ms · ease-out.
    case expand

    /// 금액 숫자가 굴러가며 바뀌고 게이지가 따라 움직임. 500ms, 끝에서 천천히 멈추는 ease-out. Figma 가이드에는 없는 값이다.
    case amountChange

    /// 토스트 등장. 200ms 기다린 뒤 300ms · ease-out.
    case toastIn

    /// 토스트 퇴장. 250ms · ease-in. 투명도만 바꾼다.
    case toastOut
}

public extension Motion {

    /// 이 프리셋의 애니메이션. "동작 줄이기"가 켜져 있으면 `nil`(즉시 바뀜)을 돌려준다.
    /// `withAnimation`처럼 상태를 바꾸는 쪽에서 쓸 때 `@Environment(\.accessibilityReduceMotion)` 값을 넘긴다.
    func animation(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : self.animation
    }
}

extension Motion {

    /// 동작 줄이기와 상관없는 원래 애니메이션.
    var animation: Animation {
        switch self {
        case .pressIn: .timingCurve(0, 0, 0.58, 1, duration: 0.08)
        case .pressOut: .timingCurve(0, 0, 0.58, 1, duration: 0.16)
        case .toggle: .timingCurve(0, 0, 0.58, 1, duration: 0.15)
        case .slide: .timingCurve(0.42, 0, 0.58, 1, duration: 0.25)
        case .cardSlide: .timingCurve(0.25, 1, 0.5, 1, duration: 0.52)
        case .voteResize: .timingCurve(0.32, 0.72, 0, 1, duration: 0.48)
        case .voteTint: .timingCurve(0, 0, 0.58, 1, duration: 0.28)
        case .voteTitleFade: .timingCurve(0, 0, 0.58, 1, duration: 0.14)
        case .voteTitleSlide: .timingCurve(0.32, 0.72, 0, 1, duration: 0.32)
        case .voteCountFade: .timingCurve(0, 0, 0.58, 1, duration: 0.22)
        case .voteCountSlide: .timingCurve(0.32, 0.72, 0, 1, duration: 0.36)
        case .expand: .timingCurve(0, 0, 0.58, 1, duration: 0.25)
        case .amountChange: .timingCurve(0.25, 1, 0.5, 1, duration: 0.5)
        case .toastIn: .timingCurve(0, 0, 0.58, 1, duration: 0.3).delay(0.2)
        case .toastOut: .timingCurve(0.42, 0, 1, 1, duration: 0.25)
        }
    }

    /// 토스트가 목록에 들어온 뒤 다 보일 때까지 걸리는 시간. `toastIn`의 대기 200ms와 등장 300ms를 더한 값.
    static let toastInTotalDuration: Duration = .milliseconds(500)

    /// 토스트가 다 보인 뒤 머무는 시간(초).
    static let toastHoldDuration: Duration = .seconds(2)

    /// 토스트가 사라지는 데 걸리는 시간. `toastOut`의 길이와 같다.
    static let toastOutDuration: Duration = .milliseconds(250)

    /// 자리 표시 위로 빛이 한 번 지나가는 시간(초). Figma에 없는 값이다.
    static let shimmerDuration: TimeInterval = 1.5
}

// MARK: - MotionModifier

/// `dsAnimation(_:value:)`이 쓰는 모디파이어. 동작 줄이기 설정을 읽는다.
struct MotionModifier<Value: Equatable>: ViewModifier {

    /// 적용할 프리셋.
    let motion: Motion

    /// 바뀔 때 애니메이션을 거는 값.
    let value: Value

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.animation(self.motion.animation(reduceMotion: self.reduceMotion), value: self.value)
    }
}

// MARK: - PressEffectModifier

/// 모든 버튼이 같이 쓰는 눌림 효과. 누르는 동안 흐려진다. 누를 때는 `pressIn`, 뗄 때는 `pressOut`을 건다.
struct PressEffectModifier: ViewModifier {

    /// 누르는 동안의 투명도.
    private static let pressedOpacity = 0.5

    /// 지금 눌려 있는지.
    let isPressed: Bool

    /// 시스템 "동작 줄이기" 설정.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let motion: Motion = self.isPressed ? .pressIn : .pressOut
        // 버튼을 눌러 같이 바뀌는 라벨의 색이나 글자에는 걸리지 않도록 투명도에만 애니메이션을 건다.
        content.animation(motion.animation(reduceMotion: self.reduceMotion)) { content in
            content.opacity(self.isPressed ? Self.pressedOpacity : 1)
        }
    }
}

public extension View {

    /// `value`가 바뀔 때 DS 모션 프리셋으로 애니메이션한다. 동작 줄이기가 켜져 있으면 즉시 바뀐다.
    func dsAnimation(_ motion: Motion, value: some Equatable) -> some View {
        modifier(MotionModifier(motion: motion, value: value))
    }
}

extension View {

    /// 누르는 동안 흐려지게 한다. DS 버튼 스타일이 쓰고, 화면에서는 `.buttonStyle(.dsPlain)`을 쓴다.
    func dsPressEffect(isPressed: Bool) -> some View {
        modifier(PressEffectModifier(isPressed: isPressed))
    }
}
