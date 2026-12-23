import SwiftUI

// MARK: - DSButtonStyle

/// Figma `button`. 알약 모양의 주요·보조·테두리·위험 버튼.
///
/// ```swift
/// Button("저장하기") { }
///     .buttonStyle(.ds(.primary))
/// ```
public struct DSButtonStyle: ButtonStyle {

    /// Figma `Style` variant.
    public enum Variant: CaseIterable, Sendable {

        /// 브랜드 색 배경. 화면의 주요 동작.
        case primary

        /// 회색 배경. 보조 동작.
        case secondary

        /// 흰 배경에 회색 테두리. 팝업의 취소, 시트의 닫기처럼 가벼운 동작.
        case outlined

        /// 빨간 배경. 삭제처럼 되돌릴 수 없는 동작.
        case danger
    }

    /// Figma 너비 설정.
    public enum Width: Sendable {

        /// 부모 너비를 채운다.
        case fill

        /// 글자에 맞춘다.
        case hug
    }

    /// 버튼 종류.
    let variant: Variant

    /// 너비 설정.
    let width: Width

    public func makeBody(configuration: Configuration) -> some View {
        DSButton(configuration: configuration, variant: self.variant, width: self.width)
    }
}

public extension ButtonStyle where Self == DSButtonStyle {

    /// DS 버튼 모양. 기본 너비는 부모를 채운다.
    static func ds(_ variant: DSButtonStyle.Variant, width: DSButtonStyle.Width = .fill) -> DSButtonStyle {
        DSButtonStyle(variant: variant, width: width)
    }
}

// MARK: - DSButton

/// `DSButtonStyle`이 그리는 뷰. 비활성 상태를 환경값에서 읽기 위해 따로 둔다.
private struct DSButton: View {

    /// 버튼 구성.
    let configuration: ButtonStyleConfiguration

    /// 버튼 종류.
    let variant: DSButtonStyle.Variant

    /// 너비 설정.
    let width: DSButtonStyle.Width

    /// 버튼이 켜져 있는지.
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        self.configuration.label
            .typography(.body3, weight: .semibold)
            .foregroundStyle(self.foregroundColor)
            .lineLimit(1)
            .padding(.horizontal, .s24)
            .padding(.vertical, .s16)
            .frame(maxWidth: self.width == .fill ? .infinity : nil)
            .background {
                PressShrinkBackground(isPressed: self.configuration.isPressed) {
                    Capsule()
                        .fill(self.backgroundColor)
                        .overlay {
                            if self.variant == .outlined {
                                Capsule().strokeBorder(Color.borderDefault, lineWidth: 1)
                            }
                        }
                }
            }
            .contentShape(Capsule())
    }

    /// 상태별 배경색.
    private var backgroundColor: Color {
        switch self.variant {
        case .primary:
            if !self.isEnabled { return .bgDisabled }
            return self.configuration.isPressed ? .brand600 : .brand500
        case .secondary:
            if !self.isEnabled { return .bgSecondary }
            return self.configuration.isPressed ? .bgTertiary : .bgSecondary
        case .outlined:
            return self.configuration.isPressed ? .bgSecondary : .bgWt
        case .danger:
            if !self.isEnabled { return .bgDisabled }
            return Color.bgDanger.opacity(self.configuration.isPressed ? 0.8 : 1)
        }
    }

    /// 상태별 글자색.
    private var foregroundColor: Color {
        switch self.variant {
        case .primary:
            .textIconPrimaryWt
        case .secondary, .outlined:
            self.isEnabled ? .textIconPrimaryBk : .textIconTertiary
        case .danger:
            .textIconPrimaryWt
        }
    }
}

#Preview {
    VStack(spacing: .s12) {
        ForEach(DSButtonStyle.Variant.allCases, id: \.self) { variant in
            Button("버튼") {}
                .buttonStyle(.ds(variant))
            Button("버튼") {}
                .buttonStyle(.ds(variant))
                .disabled(true)
            Button("버튼") {}
                .buttonStyle(.ds(variant, width: .hug))
        }
    }
    .padding(.s20)
}
