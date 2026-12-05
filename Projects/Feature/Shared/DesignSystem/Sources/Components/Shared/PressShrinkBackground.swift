import SwiftUI

/// 모션 패턴 A(눌림 줄어듦)의 배경. 내용은 그대로 두고 배경 도형만 줄인다.
/// 너비 300pt 이상이면 좌우 5pt·위아래 1pt, 그보다 좁으면 좌우 2pt·위아래 1pt 줄인다.
struct PressShrinkBackground<Background: View>: View {

    /// 지금 눌려 있는지.
    let isPressed: Bool

    /// 줄어들 배경.
    @ViewBuilder let background: () -> Background

    var body: some View {
        GeometryReader { proxy in
            let insets = Self.insets(width: proxy.size.width)
            self.background()
                .padding(.horizontal, self.isPressed ? insets.width : 0)
                .padding(.vertical, self.isPressed ? insets.height : 0)
        }
        .dsPressAnimation(isPressed: self.isPressed)
    }

    /// 눌렸을 때 줄일 양. `width`는 좌우 한쪽, `height`는 위아래 한쪽 값이다.
    static func insets(width: CGFloat) -> CGSize {
        width >= 300 ? CGSize(width: 5, height: 1) : CGSize(width: 2, height: 1)
    }
}
