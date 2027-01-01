import SwiftUI

import DesignSystem

// MARK: - LoginView

/// 첫 실행 시 스플래시에서 로그인으로 전환한다.
///
/// ```swift
/// LoginView()
/// ```
public struct LoginView: View {

    /// 동작 줄이기를 켜면 마지막 프레임을 바로 보여 준다.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 화면이 나타나면 전환을 한 번 시작한다.
    @State private var started = false

    /// 인증 방식 선택을 앱에 전달한다.
    private let onSelect: (LoginProvider) -> Void

    /// 소셜 인증을 연결하는 앱이 로그인 방식을 처리한다.
    public init(onSelect: @escaping (LoginProvider) -> Void = { _ in }) {
        self.onSelect = onSelect
    }

    /// 모든 레이어가 같은 재생 시간을 사용해 프레임이 밀려도 동기를 유지한다.
    public var body: some View {
        GeometryReader { container in
            let insets = container.safeAreaInsets
            // 듀오의 한쪽 상태 표시줄만큼 반대쪽도 비워 버튼을 화면 중앙에 맞춘다.
            let margin = max(Space.s16.rawValue, insets.leading, insets.trailing)
            self.animation(buttonMargin: margin)
                .ignoresSafeArea()
        }
        .onAppear { self.started = true }
        .preferredColorScheme(.dark)
    }

    private func animation(buttonMargin: CGFloat) -> some View {
        GeometryReader { proxy in
            if self.reduceMotion {
                self.screen(size: proxy.size, buttonMargin: buttonMargin, time: .end)
            } else {
                KeyframeAnimator(initialValue: 0.0, trigger: self.started) { elapsed in
                    self.screen(size: proxy.size, buttonMargin: buttonMargin, time: LoginMotion(elapsed: elapsed))
                } keyframes: { _ in
                    LinearKeyframe(LoginMotion.end.elapsed, duration: LoginMotion.end.elapsed)
                }
            }
        }
    }

    /// 작은 화면에서도 버튼 높이는 유지하고 아래 여백을 줄인다.
    private func screen(size: CGSize, buttonMargin: CGFloat, time: LoginMotion) -> some View {
        let duo = DuoLayout(size: size, sideInset: buttonMargin)
        let available = max(Layout.minimumBottom, size.height - Layout.actionsBottom)
        let bottom = duo?.bottom ?? min(Layout.bottom, available)
        // 버튼 여백이 바뀌어도 스플래시 일러스트의 도착 위치는 유지한다.
        let artworkBottom = duo?.bottom ?? min(Layout.artworkBottom, available)
        let artworkAnchor = size.height - artworkBottom - LoginButtons.height
        let buttonTop = size.height - bottom - LoginButtons.height
        return ZStack(alignment: .top) {
            Layout.background
            LoginArtwork(time: time, size: size, buttonTop: artworkAnchor, duo: duo)
            LoginButtons(onSelect: self.onSelect)
                .frame(maxWidth: Layout.buttonMaxWidth)
                .padding(.horizontal, buttonMargin)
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
    static let buttonMaxWidth: CGFloat = 440
    static let bottom: CGFloat = 100
    static let artworkBottom: CGFloat = 146
    static let minimumBottom: CGFloat = 84
    static let actionsBottom: CGFloat = 728
}

#Preview {
    LoginView()
}
