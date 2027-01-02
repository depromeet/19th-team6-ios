import SwiftUI

import Lottie

// MARK: - BudgetCharacter

/// 예산 요약 카드 오른쪽 아래의 캐릭터. 목표를 넘었는지에 따라 다른 모션을 반복 재생한다.
/// "동작 줄이기"를 켰으면 첫 장면에 멈춰 있다.
struct BudgetCharacter: View {

    /// 목표를 넘었는지. 넘었으면 불꽃이 있는 모션을 재생한다.
    let isOver: Bool

    /// "동작 줄이기"를 켰는지.
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        LottieView(animation: .named(self.animationName, bundle: .module))
            .playbackMode(self.playbackMode)
            .frame(width: Layout.width, height: Layout.height)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// 재생할 Lottie 파일의 이름.
    private var animationName: String {
        self.isOver ? "budget_character_over" : "budget_character_safe"
    }

    /// 반복 재생하거나 첫 장면에 멈춘다.
    private var playbackMode: LottiePlaybackMode {
        if self.reduceMotion {
            .paused(at: .progress(0))
        } else {
            .playing(.fromProgress(0, toProgress: 1, loopMode: .loop))
        }
    }
}

// MARK: - Layout

/// 캐릭터 모션의 Figma 값.
private enum Layout {

    static let width: CGFloat = 144
    static let height: CGFloat = 174
}

// MARK: - Preview

#Preview {
    HStack {
        BudgetCharacter(isOver: false)
        BudgetCharacter(isOver: true)
    }
}
