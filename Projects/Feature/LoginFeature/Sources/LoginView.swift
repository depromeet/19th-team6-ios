import SwiftUI

import DesignSystem

// MARK: - LoginView

/// 첫 실행 시 스플래시에서 로그인으로 전환한다.
///
/// ```swift
/// LoginView { isGuest = true }
/// ```
public struct LoginView: View {

    /// 동작 줄이기를 켜면 마지막 프레임을 바로 보여 준다.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 화면이 나타나면 전환을 한 번 시작한다.
    @State private var started = false

    /// 비회원으로 가계부를 연다.
    private let onGuest: () -> Void

    /// 앱이 비회원 진입을 처리하도록 연결한다.
    public init(onGuest: @escaping () -> Void) {
        self.onGuest = onGuest
    }

    /// 모든 레이어가 같은 재생 시간을 사용해 프레임이 밀려도 동기를 유지한다.
    public var body: some View {
        GeometryReader { proxy in
            if self.reduceMotion {
                self.screen(size: proxy.size, time: .end)
            } else {
                KeyframeAnimator(initialValue: 0.0, trigger: self.started) { elapsed in
                    self.screen(size: proxy.size, time: LoginMotion(elapsed: elapsed))
                } keyframes: { _ in
                    LinearKeyframe(LoginMotion.end.elapsed, duration: LoginMotion.end.elapsed)
                }
            }
        }
        .ignoresSafeArea()
        .onAppear { self.started = true }
        .preferredColorScheme(.dark)
    }

    /// 작은 화면에서도 버튼 높이는 유지하고 아래 여백을 줄인다.
    private func screen(size: CGSize, time: LoginMotion) -> some View {
        let bottom = min(Layout.bottom, max(Layout.minimumBottom, size.height - Layout.actionsBottom))
        let buttonTop = size.height - bottom - LoginButtons.height
        return ZStack(alignment: .top) {
            Layout.background
            LoginArtwork(time: time, size: size, buttonTop: buttonTop)
            LoginButtons(onGuest: self.onGuest)
                .padding(.horizontal, .s16)
                .opacity(time.buttonOpacity)
                .offset(y: buttonTop + Space.s16.rawValue * (1 - time.buttonProgress))
                .disabled(!time.canInteract)
                .accessibilityHidden(!time.canInteract)
        }
        .clipped()
    }
}

// MARK: - Layout

/// 말풍선 원본의 배경색과 화면 하단 기준이다.
private enum Layout {

    static let background = Color(.sRGB, white: 23 / 255, opacity: 1)
    static let bottom: CGFloat = 98
    static let minimumBottom: CGFloat = 36
    static let actionsBottom: CGFloat = 776
}

#Preview {
    LoginView {}
}
