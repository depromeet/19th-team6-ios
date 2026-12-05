import SwiftUI

// MARK: - DSTextButtonStyle

/// Figma `text_button`. 배경 없는 글자 버튼. 누르면 뒤에 회색 배경이 나타난다(모션 패턴 B).
///
/// ```swift
/// Button("전체 보기") { }
///     .buttonStyle(.dsText(.small))
/// ```
public struct DSTextButtonStyle: ButtonStyle {

    /// Figma `Size` variant.
    public enum Size: CaseIterable, Sendable {

        /// caption1 글자.
        case small

        /// body3 글자, 높이 32.
        case medium
    }

    /// 크기.
    let size: Size

    /// 선택된(Active) 상태인지. 켜지면 브랜드 색 글자가 된다.
    let isActive: Bool

    public func makeBody(configuration: Configuration) -> some View {
        DSTextButton(configuration: configuration, size: self.size, isActive: self.isActive)
    }
}

public extension ButtonStyle where Self == DSTextButtonStyle {

    /// DS 글자 버튼 모양.
    static func dsText(_ size: DSTextButtonStyle.Size, isActive: Bool = false) -> DSTextButtonStyle {
        DSTextButtonStyle(size: size, isActive: isActive)
    }
}

// MARK: - DSTextButton

/// `DSTextButtonStyle`이 그리는 뷰.
private struct DSTextButton: View {

    /// 버튼 구성.
    let configuration: ButtonStyleConfiguration

    /// 크기.
    let size: DSTextButtonStyle.Size

    /// 선택된 상태인지.
    let isActive: Bool

    /// 버튼이 켜져 있는지.
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        self.configuration.label
            .typography(self.size == .small ? .caption1 : .body3, weight: .semibold)
            .foregroundStyle(self.foregroundColor)
            .lineLimit(1)
            .padding(.horizontal, self.size == .small ? 0 : Space.s4.rawValue)
            .frame(minHeight: self.size == .small ? nil : 32)
            .background {
                Capsule()
                    .fill(.bgSecondary)
                    .padding(.horizontal, self.size == .small ? -Space.s8.rawValue : -Space.s6.rawValue)
                    .padding(.vertical, self.size == .small ? -Space.s4.rawValue : 0)
                    .opacity(self.configuration.isPressed ? 1 : 0)
                    .dsPressAnimation(isPressed: self.configuration.isPressed)
            }
            .contentShape(Rectangle())
    }

    /// 상태별 글자색.
    private var foregroundColor: Color {
        if !self.isEnabled { return .textIconTertiary }
        if self.isActive { return .brand600 }
        return self.size == .small ? .textIconSecondary : .textIconPrimaryBk
    }
}

#Preview {
    VStack(spacing: .s24) {
        ForEach(DSTextButtonStyle.Size.allCases, id: \.self) { size in
            HStack(spacing: .s24) {
                Button("텍스트") {}
                    .buttonStyle(.dsText(size))
                Button("텍스트") {}
                    .buttonStyle(.dsText(size, isActive: true))
            }
        }
    }
}
