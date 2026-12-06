import SwiftUI

import DesignSystem

// MARK: - GroupHomeUnlistedValue

/// 그룹 홈 Figma에는 있지만 DesignSystem에는 없는 값. DS에 추가되면 DS의 것으로 바꾼다.
enum GroupHomeUnlistedValue {

    /// DS에 없는 값: 살까말까 섹션 배경 그라데이션의 위쪽 색 #E8F0ED.
    static let sectionGradientTop = Color(red: 232 / 255, green: 240 / 255, blue: 237 / 255)

    /// DS에 없는 값: 상품 이미지의 모서리 반지름 16. DS의 모서리 토큰은 8, 12, 20, 24다.
    static let productImageRadius: CGFloat = 16

    /// DS에 없는 값: 카드의 옅은 그림자 색(검정 4%).
    static let cardShadowColor = Color.black.opacity(0.04)

    /// DS에 없는 값: 오른쪽 선택지(사지마 · B)를 고른 투표 버튼의 빨강 #EA5455. Figma에도 변수 없이 직접 쓴 값이다.
    static let voteRightChosenBackground = Color(red: 234 / 255, green: 84 / 255, blue: 85 / 255)

    /// DS에 없는 값: A · B 표시의 배경색 bg/bk(#121212). DS 의미 색에 배경용 검정이 없어, 같은 값인 `textIconPrimaryBk`를 쓴다.
    static let optionBadgeBackground = Color.textIconPrimaryBk

    /// DS에 없는 값: 카드 그림자의 반지름. Figma 흐림 2에 해당한다.
    static let cardShadowRadius: CGFloat = 1
}
