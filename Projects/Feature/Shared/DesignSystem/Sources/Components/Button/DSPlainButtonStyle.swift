import SwiftUI

// MARK: - DSPlainButtonStyle

/// 모양은 라벨 그대로 두고 눌림 효과만 주는 버튼. 화면에서 직접 그린 버튼에 `.plain` 대신 쓴다.
///
/// ```swift
/// Button { } label: { Text("2026. 12") }
///     .buttonStyle(.dsPlain)
/// ```
public struct DSPlainButtonStyle: ButtonStyle {

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .dsPressEffect(isPressed: configuration.isPressed)
    }
}

public extension ButtonStyle where Self == DSPlainButtonStyle {

    /// 라벨 모양 그대로 눌림 효과만 주는 버튼 모양.
    static var dsPlain: DSPlainButtonStyle {
        DSPlainButtonStyle()
    }
}

#Preview {
    Button {} label: {
        Text("눌러 보세요")
            .typography(.body3, weight: .semibold)
            .foregroundStyle(.textIconPrimaryBk)
    }
    .buttonStyle(.dsPlain)
}
