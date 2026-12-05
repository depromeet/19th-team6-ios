import SwiftUI

// MARK: - Space

/// Figma `space/*` 변수. 간격과 여백에 쓴다.
/// `padding`, `VStack`·`HStack`의 `spacing`에는 `.s16`처럼 쓰고, `CGFloat`가 필요한 곳에는 `Space.s16.rawValue`를 쓴다.
public enum Space: CGFloat, CaseIterable {

    /// `space/2`.
    case s2 = 2

    /// `space/4`.
    case s4 = 4

    /// `space/6`.
    case s6 = 6

    /// `space/8`.
    case s8 = 8

    /// `space/12`.
    case s12 = 12

    /// `space/16`.
    case s16 = 16

    /// `space/20`.
    case s20 = 20

    /// `space/24`.
    case s24 = 24

    /// `space/32`.
    case s32 = 32

    /// `space/64`.
    case s64 = 64
}

public extension View {

    /// 네 방향에 여백을 준다.
    func padding(_ space: Space) -> some View { self.padding(space.rawValue) }

    /// 지정한 방향에 여백을 준다.
    func padding(_ edges: Edge.Set, _ space: Space) -> some View { self.padding(edges, space.rawValue) }
}

public extension VStack {

    /// 간격 토큰으로 세로 스택을 만든다.
    init(alignment: HorizontalAlignment = .center, spacing: Space, @ViewBuilder content: () -> Content) {
        self.init(alignment: alignment, spacing: spacing.rawValue, content: content)
    }
}

public extension HStack {

    /// 간격 토큰으로 가로 스택을 만든다.
    init(alignment: VerticalAlignment = .center, spacing: Space, @ViewBuilder content: () -> Content) {
        self.init(alignment: alignment, spacing: spacing.rawValue, content: content)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: .s12) {
        ForEach(Space.allCases, id: \.self) { space in
            HStack(spacing: .s12) {
                Text(String(describing: space))
                    .typography(.caption1, weight: .medium)
                    .frame(minWidth: 32, alignment: .leading)
                HStack(spacing: space) {
                    Color.brand500.frame(width: 16, height: 16)
                    Color.brand500.frame(width: 16, height: 16)
                }
                Color.brand500
                    .frame(width: 16, height: 16)
                    .padding(space)
                    .background(.brand100)
            }
        }
    }
    .padding(.s20)
}
