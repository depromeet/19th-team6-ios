import SwiftUI

// MARK: - SpaceToken

/// 오버로드에 넘기는 간격 토큰. 값은 `Space`와 같다.
public enum SpaceToken: CGFloat {

    /// `space/*`.
    case s2 = 2, s4 = 4, s6 = 6, s8 = 8, s12 = 12, s16 = 16, s20 = 20, s24 = 24, s32 = 32, s64 = 64
}

public extension View {

    /// 네 방향에 여백을 준다.
    func padding(_ space: SpaceToken) -> some View { self.padding(space.rawValue) }

    /// 지정한 방향에 여백을 준다.
    func padding(_ edges: Edge.Set, _ space: SpaceToken) -> some View { self.padding(edges, space.rawValue) }
}

public extension VStack {

    /// 간격 토큰으로 세로 스택을 만든다.
    init(alignment: HorizontalAlignment = .center, spacing: SpaceToken, @ViewBuilder content: () -> Content) {
        self.init(alignment: alignment, spacing: spacing.rawValue, content: content)
    }
}

public extension HStack {

    /// 간격 토큰으로 가로 스택을 만든다.
    init(alignment: VerticalAlignment = .center, spacing: SpaceToken, @ViewBuilder content: () -> Content) {
        self.init(alignment: alignment, spacing: spacing.rawValue, content: content)
    }
}
