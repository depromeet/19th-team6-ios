import SwiftUI

import DesignSystem

// MARK: - GroupHomeUnlistedValue

/// 그룹 홈 Figma에는 있지만 DesignSystem에는 없는 값. DS에 추가되면 DS의 것으로 바꾼다.
enum GroupHomeUnlistedValue {

    /// DS에 없는 값: 살까말까 섹션 배경 그라데이션의 위쪽 색 #E8F0ED.
    static let sectionGradientTop = Color(red: 232 / 255, green: 240 / 255, blue: 237 / 255)

    /// DS에 없는 값: 카드의 옅은 그림자 색(검정 4%).
    static let cardShadowColor = Color.black.opacity(0.04)

    /// DS에 없는 값: 카드 그림자의 반지름. Figma 흐림 2에 해당한다.
    static let cardShadowRadius: CGFloat = 1
}
