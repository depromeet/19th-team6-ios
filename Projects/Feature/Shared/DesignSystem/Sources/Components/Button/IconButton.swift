import SwiftUI

// MARK: - IconButton

/// Figma `icon_button`. 아이콘만 있는 버튼. 자리는 아이콘 크기인 24pt만 차지하고, 눌리는 영역만 사방으로 더 넓다.
///
/// ```swift
/// IconButton(.close, accessibilityLabel: "닫기") { dismiss() }
/// ```
public struct IconButton: View {

    /// 눌리는 영역의 크기. 자리와 아이콘 크기는 바뀌지 않는다.
    public enum TouchSize: CaseIterable, Sendable {

        /// 지름 44pt.
        case large

        /// 지름 32pt. 옆에 다른 버튼이 가까이 있을 때 쓴다.
        case small
    }

    /// 그릴 아이콘.
    private let icon: Icon

    /// 눌리는 영역의 크기.
    private let touchSize: TouchSize

    /// VoiceOver가 읽을 이름.
    private let accessibilityLabel: String

    /// 눌렀을 때 할 일.
    private let action: () -> Void

    /// 아이콘 버튼을 만든다. 아이콘만 있으므로 VoiceOver 이름을 꼭 받는다.
    public init(_ icon: Icon, touchSize: TouchSize = .large, accessibilityLabel: String, action: @escaping () -> Void) {
        self.icon = icon
        self.touchSize = touchSize
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        Button(action: self.action) {
            IconView(self.icon, size: .s24)
        }
        .buttonStyle(IconButtonStyle(touchDiameter: self.touchSize == .large ? 44 : 32))
        .accessibilityLabel(self.accessibilityLabel)
    }
}

// MARK: - IconButtonStyle

/// `IconButton`의 모양.
private struct IconButtonStyle: ButtonStyle {

    /// 눌리는 원의 지름.
    let touchDiameter: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.textIconPrimaryBk)
            .frame(width: self.touchDiameter, height: self.touchDiameter)
            .contentShape(Circle())
            // 눌리는 영역은 그대로 두고 자리만 아이콘 크기로 되돌린다.
            .padding((IconSize.s24.points - self.touchDiameter) / 2)
            .dsPressEffect(isPressed: configuration.isPressed)
    }
}

// MARK: - GlassAddButton

/// 글래스 배경의 원형 추가 버튼.
public struct GlassAddButton: View {

    /// 스크롤 콘텐츠가 버튼에 가려지지 않도록 여백을 줄 때 쓰는 지름.
    public static let diameter: CGFloat = 56

    private let accessibilityLabel: String
    private let tint: Color?
    private let action: () -> Void

    public init(accessibilityLabel: String, tint: Color? = nil, action: @escaping () -> Void) {
        self.accessibilityLabel = accessibilityLabel
        self.tint = tint
        self.action = action
    }

    public var body: some View {
        Button(action: self.action) {
            IconView(.plus, size: .s28)
                .foregroundStyle(.textIconPrimaryWt)
                .frame(width: Self.diameter, height: Self.diameter)
                .contentShape(.circle)
        }
        .accessibilityLabel(self.accessibilityLabel)
        .dsGlass(
            in: .circle,
            tint: self.tint,
            isInteractive: true,
            fallbackBackground: self.tint ?? .brand600
        )
    }
}

#Preview {
    HStack(spacing: .s16) {
        IconButton(.close, accessibilityLabel: "닫기") {}
        IconButton(.more, touchSize: .small, accessibilityLabel: "더보기") {}
    }
}
