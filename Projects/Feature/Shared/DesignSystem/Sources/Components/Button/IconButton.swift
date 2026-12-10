import SwiftUI

// MARK: - IconButton

/// Figma `icon_button`. 아이콘만 있는 원형 버튼. 누르면 원형 회색 배경이 나타나고 아이콘이 줄어든다.
///
/// ```swift
/// IconButton(.close, accessibilityLabel: "닫기") { dismiss() }
/// ```
public struct IconButton: View {

    /// Figma `Size` variant.
    public enum Size: CaseIterable, Sendable {

        /// 44pt 터치 영역.
        case large

        /// 32pt 터치 영역.
        case small
    }

    /// 그릴 아이콘.
    private let icon: Icon

    /// 크기.
    private let size: Size

    /// VoiceOver가 읽을 이름.
    private let accessibilityLabel: String

    /// 눌렀을 때 할 일.
    private let action: () -> Void

    /// 아이콘 버튼을 만든다. 아이콘만 있으므로 VoiceOver 이름을 꼭 받는다.
    public init(_ icon: Icon, size: Size = .large, accessibilityLabel: String, action: @escaping () -> Void) {
        self.icon = icon
        self.size = size
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        Button(action: self.action) {
            IconView(self.icon, size: .s24)
        }
        .buttonStyle(IconButtonStyle(diameter: self.size == .large ? 44 : 32))
        .accessibilityLabel(self.accessibilityLabel)
    }
}

// MARK: - IconButtonStyle

/// `IconButton`의 눌림 모양.
private struct IconButtonStyle: ButtonStyle {

    /// 원의 지름.
    let diameter: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            // 눌리면 24pt 아이콘이 20pt로 줄어든다.
                .scaleEffect(configuration.isPressed ? 20.0 / 24.0 : 1)
                .foregroundStyle(.textIconPrimaryBk)
                .frame(width: self.diameter, height: self.diameter)
                .background {
                    Circle()
                        .fill(.bgSecondary)
                        .opacity(configuration.isPressed ? 1 : 0)
                }
                .contentShape(Circle())
                .dsPressAnimation(isPressed: configuration.isPressed)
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
            fallbackBackground: self.tint ?? .brand500
        )
    }
}

#Preview {
    HStack(spacing: .s16) {
        IconButton(.close, accessibilityLabel: "닫기") {}
        IconButton(.more, size: .small, accessibilityLabel: "더보기") {}
    }
}
