import SwiftUI

// MARK: - RadiusToken

/// 오버로드에 넘기는 모서리 토큰. 값은 `Radius`와 같다.
public enum RadiusToken: CGFloat {

    /// `radius/*`.
    case r8 = 8, r12 = 12, r20 = 20, r24 = 24
}

public extension RoundedRectangle {

    /// 모서리 토큰으로 둥근 사각형을 만든다.
    init(cornerRadius: RadiusToken) {
        self.init(cornerRadius: cornerRadius.rawValue)
    }
}
