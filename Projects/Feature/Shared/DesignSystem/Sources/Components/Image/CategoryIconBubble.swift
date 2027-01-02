import SwiftUI

// MARK: - CategoryIconBubble

/// 연한 색 동그라미 안의 카테고리 아이콘. 내역이나 카테고리 목록의 줄 왼쪽에 둔다.
/// 아이콘을 고르는 칸에는 쓰지 않는다. 그 칸은 더 크고 배경이 항상 회색이다.
///
/// ```swift
/// CategoryIconBubble(CategoryIcon(iconKey: category.iconKey))
/// CategoryIconBubble(nil) // 카테고리를 고르기 전
/// CategoryIconBubble(.food, size: .small) // 칩 안
/// ```
public struct CategoryIconBubble: View {

    /// 동그라미의 크기.
    public enum Size: Sendable {

        /// 목록의 줄에 두는 크기. 동그라미 40, 아이콘 24다.
        case regular

        /// 칩 안에 두는 크기. 동그라미 28, 아이콘 18이다.
        case small
    }

    /// 그릴 아이콘. 카테고리를 고르기 전이면 `nil`이고, 회색 점 세 개를 그린다.
    private let icon: CategoryIcon?

    /// 동그라미의 크기.
    private let size: Size

    /// 동그라미를 만든다. 아직 고른 카테고리가 없으면 `nil`을 넘긴다.
    public init(_ icon: CategoryIcon?, size: Size = .regular) {
        self.icon = icon
        self.size = size
    }

    public var body: some View {
        self.content
            .frame(width: self.size.diameter, height: self.size.diameter)
            .background(self.icon?.backgroundColor ?? .bgSecondary, in: .circle)
    }

    /// 동그라미 안의 그림.
    @ViewBuilder
    private var content: some View {
        if let icon = self.icon {
            IconView(icon, size: self.size.iconSize)
        } else {
            IconView(.moreCircle, size: self.size.iconSize)
                .foregroundStyle(.textIconSecondary)
        }
    }
}

// MARK: - Figma 값

private extension CategoryIconBubble.Size {

    /// 동그라미의 지름.
    var diameter: CGFloat {
        switch self {
        case .regular: 40
        case .small: 28
        }
    }

    /// 안에 들어가는 아이콘의 크기.
    var iconSize: IconSize {
        switch self {
        case .regular: .s24
        case .small: .s18
        }
    }
}

#Preview {
    HStack(spacing: .s12) {
        CategoryIconBubble(.food)
        CategoryIconBubble(.salary)
        CategoryIconBubble(nil)
        CategoryIconBubble(.food, size: .small)
    }
}
