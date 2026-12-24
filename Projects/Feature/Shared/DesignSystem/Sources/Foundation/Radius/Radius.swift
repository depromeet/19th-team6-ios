import SwiftUI

// MARK: - Radius

/// Figma `radius/*` 변수. 모서리 둥글기에 쓴다.
/// `radius/full`(999)은 두지 않는다. `Capsule()`을 쓴다.
public enum Radius: CGFloat, CaseIterable {

    /// `radius/8`.
    case r8 = 8

    /// `radius/12`.
    case r12 = 12

    /// `radius/16`.
    case r16 = 16

    /// `radius/20`.
    case r20 = 20

    /// `radius/24`.
    case r24 = 24

    /// `radius/28`.
    case r28 = 28
}

public extension RoundedRectangle {

    /// 모서리 토큰으로 둥근 사각형을 만든다.
    init(cornerRadius: Radius) {
        self.init(cornerRadius: cornerRadius.rawValue)
    }
}

public extension Shape where Self == RoundedRectangle {

    static func rect(cornerRadius: Radius) -> Self {
        RoundedRectangle(cornerRadius: cornerRadius)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: .s16) {
        ForEach(Radius.allCases, id: \.self) { radius in
            HStack(spacing: .s12) {
                Text(String(describing: radius))
                    .typography(.caption1, weight: .medium)
                    .frame(minWidth: 32, alignment: .leading)
                RoundedRectangle(cornerRadius: radius)
                    .fill(.brand100)
                    .frame(width: 64, height: 64)
                Color.clear
                    .frame(width: 64, height: 64)
                    .background(.brand600, in: .rect(cornerRadius: radius))
                Color.brand500
                    .frame(width: 64, height: 64)
                    .clipShape(.rect(cornerRadius: radius))
            }
        }
    }
    .padding(.s20)
}
