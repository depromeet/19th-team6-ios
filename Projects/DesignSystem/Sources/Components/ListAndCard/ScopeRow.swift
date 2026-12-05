import SwiftUI

// MARK: - ScopeRow

/// Figma `scope_row`. 공개 범위처럼 누르면 다른 화면으로 가는 한 줄.
///
/// ```swift
/// ScopeRow(title: "친구에게 공개") { isScopePresented = true }
/// ```
public struct ScopeRow: View {

    /// 보여 줄 글자.
    private let title: String

    /// 눌렀을 때 할 일.
    private let action: () -> Void

    /// 범위 줄을 만든다.
    public init(title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: self.action) {
            HStack(spacing: Space.s8) {
                IconView(.share, size: .s20)
                Text(self.title)
                    .typography(.body3, weight: .medium)
                    .lineLimit(1)
                Spacer(minLength: 0)
                IconView(.chevronRight, size: .s20)
                    .foregroundStyle(.textIconTertiary)
            }
            .foregroundStyle(.textIconSecondary)
        }
        .buttonStyle(ScopeRowButtonStyle())
    }
}

// MARK: - ScopeRowButtonStyle

/// `ScopeRow`의 눌림 모양. 좌우로 8pt 넓은 회색 배경이 나타난다(모션 패턴 B).
private struct ScopeRowButtonStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(minHeight: 48)
            .background {
                RoundedRectangle(cornerRadius: Radius.r12)
                    .fill(.bgSecondary)
                    .padding(.horizontal, -Space.s8)
                    .opacity(configuration.isPressed ? 1 : 0)
                    .dsPressAnimation(isPressed: configuration.isPressed)
            }
            .contentShape(Rectangle())
    }
}

#Preview {
    ScopeRow(title: "친구에게 공개") {}
        .padding(Space.s20)
}
