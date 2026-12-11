import SwiftUI

// MARK: - PressDimButtonStyle

/// 눌린 동안 흐려지는 버튼 스타일. 앱의 모든 버튼이 이 눌림 피드백을 같이 쓴다.
///
/// ```swift
/// Button { } label: { Text("열기") }
///     .buttonStyle(.dsPress)
/// ```
public struct PressDimButtonStyle: ButtonStyle {

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .dsPressDim(isPressed: configuration.isPressed)
    }
}

public extension ButtonStyle where Self == PressDimButtonStyle {

    /// 눌린 동안 흐려지는 버튼 스타일.
    static var dsPress: PressDimButtonStyle { PressDimButtonStyle() }
}

extension View {

    /// 눌리면 바로 흐려지고, 손을 떼면 서서히 돌아온다.
    func dsPressDim(isPressed: Bool) -> some View {
        self
            .opacity(isPressed ? 0.4 : 1)
            .animation(isPressed ? nil : .easeOut(duration: 0.2), value: isPressed)
    }
}
