import SwiftUI

// MARK: - CategoryIconBubble

/// 연한 색 동그라미 안의 카테고리 아이콘. 내역이나 카테고리 목록의 줄 왼쪽에 둔다.
/// 아이콘을 고르는 칸에는 쓰지 않는다. 그 칸은 더 크고 배경이 항상 회색이다.
///
/// ```swift
/// CategoryIconBubble(CategoryIcon(iconKey: category.iconKey))
/// CategoryIconBubble(nil) // 카테고리를 고르기 전
/// ```
public struct CategoryIconBubble: View {

    /// 그릴 아이콘. 카테고리를 고르기 전이면 `nil`이고, 회색 점 세 개를 그린다.
    private let icon: CategoryIcon?

    /// 동그라미를 만든다. 아직 고른 카테고리가 없으면 `nil`을 넘긴다.
    public init(_ icon: CategoryIcon?) {
        self.icon = icon
    }

    public var body: some View {
        self.content
            .frame(width: Layout.size, height: Layout.size)
            .background(self.icon?.backgroundColor ?? .bgSecondary, in: .circle)
    }

    /// 동그라미 안의 그림.
    @ViewBuilder
    private var content: some View {
        if let icon = self.icon {
            IconView(icon, size: .s24)
        } else {
            IconView(.moreCircle, size: .s24)
                .foregroundStyle(.textIconSecondary)
        }
    }
}

// MARK: - Layout

/// 카테고리 아이콘 동그라미의 Figma 값.
private enum Layout {

    static let size: CGFloat = 40
}

#Preview {
    HStack(spacing: .s12) {
        CategoryIconBubble(.food)
        CategoryIconBubble(.salary)
        CategoryIconBubble(nil)
    }
}
