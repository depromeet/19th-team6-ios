import SwiftUI

// MARK: - EmptyStateView

/// Figma `empty_state`. 빈 화면이나 연결 오류처럼 보여 줄 내용이 없을 때의 안내. 놓는 자리와 바깥 여백은 쓰는 쪽이 정한다.
///
/// ```swift
/// EmptyStateView(character: .thinking, title: "아직 댓글이 없어요", description: "가장 먼저 의견을 남겨보세요")
///
/// EmptyStateView(character: .stop, title: "인터넷 연결이 원활하지 않아요", description: "다시 시도해 주세요") {
///     Button("다시 시도") { }
/// }
/// ```
public struct EmptyStateView<Actions: View>: View {

    /// 맨 위에 보이는 뭉치 포즈.
    let character: CharacterPose

    /// 상황을 알리는 문구.
    let title: String

    /// 제목 아래의 보조 문구.
    let description: String

    /// 문구 아래의 버튼. 없으면 빈 뷰다.
    let actions: Actions

    /// 포즈, 문구, 버튼을 받아 만든다.
    public init(
        character: CharacterPose,
        title: String,
        description: String,
        @ViewBuilder actions: () -> Actions = { EmptyView() }
    ) {
        self.character = character
        self.title = title
        self.description = description
        self.actions = actions()
    }

    /// 뷰 본문.
    public var body: some View {
        VStack(spacing: .s16) {
            Image(character: self.character)
                .resizable()
                .scaledToFit()
                .padding(Layout.characterInset)
                .frame(width: Layout.characterSize, height: Layout.characterSize)
                .accessibilityHidden(true)
            VStack(spacing: .s4) {
                Text(self.title)
                    .typography(.body2, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                Text(self.description)
                    .typography(.caption1, weight: .medium)
                    .foregroundStyle(.textIconSecondary)
            }
            .multilineTextAlignment(.center)
            self.actions
                .buttonStyle(EmptyStateButtonStyle())
        }
        .padding(.horizontal, .s16)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - EmptyStateButtonStyle

/// Figma `button_post`. 안내에서 다음 행동을 시작하는 초록 버튼.
private struct EmptyStateButtonStyle: ButtonStyle {

    /// 초록 배경을 입히고, 누르는 동안 눌림 효과를 준다.
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .typography(.caption1, weight: .semibold)
            .foregroundStyle(.textIconPrimaryWt)
            .padding(.horizontal, .s20)
            .padding(.vertical, .s12)
            .background(.brand600, in: .rect(cornerRadius: .r8))
            .contentShape(.rect(cornerRadius: .r8))
            .dsPressEffect(isPressed: configuration.isPressed)
    }
}

// MARK: - Layout

/// 안내의 Figma 값.
private enum Layout {

    static let characterSize: CGFloat = 56
    static let characterInset: CGFloat = 3.27
}

#Preview {
    VStack(spacing: .s64) {
        EmptyStateView(
            character: .stop,
            title: "인터넷 연결이 원활하지 않아요",
            description: "연결 상태를 확인하고 다시 시도해 주세요"
        ) {
            Button("다시 시도") {}
        }
        EmptyStateView(character: .thinking, title: "아직 댓글이 없어요", description: "가장 먼저 의견을 남겨보세요")
    }
}
