import SwiftUI

// MARK: - LinkCard

/// Figma `link_card`, `link_card_small`. 링크 주소를 보여 주는 유리 느낌의 카드.
///
/// ```swift
/// LinkCard(title: "https://moongchi.app", size: .regular) { openURL(url) }
/// ```
public struct LinkCard: View {

    /// 카드 크기.
    public enum Size: CaseIterable, Sendable {

        /// Figma `link_card`. 화살표가 있다.
        case regular

        /// Figma `link_card_small`. 화살표가 없다.
        case small
    }

    /// 보여 줄 글자(보통 링크 주소나 제목).
    private let title: String

    /// 크기.
    private let size: Size

    /// 눌렀을 때 할 일.
    private let action: () -> Void

    /// 링크 카드를 만든다.
    public init(title: String, size: Size = .regular, action: @escaping () -> Void) {
        self.title = title
        self.size = size
        self.action = action
    }

    public var body: some View {
        Button(action: self.action) {
            HStack(spacing: self.size == .regular ? Space.s8 : Space.s6) {
                IconView(.link, size: self.size == .regular ? .s20 : .s16)
                    .foregroundStyle(.textIconSecondary)
                Text(self.title)
                    .typography(self.size == .regular ? .body3 : .caption1, weight: .medium)
                    .foregroundStyle(.textIconPrimaryBk)
                    .lineLimit(1)
                    .truncationMode(.tail)
                if self.size == .regular {
                    Spacer(minLength: 0)
                    IconView(.chevronRight, size: .s20)
                        .foregroundStyle(.textIconTertiary)
                }
            }
            .padding(.horizontal, self.size == .regular ? Space.s16 : Space.s12)
            .padding(.vertical, self.size == .regular ? Space.s12 : Space.s8)
        }
        .buttonStyle(LinkCardButtonStyle())
    }
}

// MARK: - LinkCardButtonStyle

/// `LinkCard`의 눌림 모양. 유리 배경만 줄어든다(모션 패턴 A).
private struct LinkCardButtonStyle: ButtonStyle {

    /// Figma 유리 테두리 색 #E8E8E8. Figma 변수가 없어 이 컴포넌트 안에만 둔다.
    private static let glassStroke = Color(red: 232 / 255, green: 232 / 255, blue: 232 / 255)

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background {
                PressShrinkBackground(isPressed: configuration.isPressed) {
                    RoundedRectangle(cornerRadius: Radius.r12)
                        .fill(.bgWt)
                        .overlay {
                            RoundedRectangle(cornerRadius: Radius.r12)
                                .strokeBorder(Self.glassStroke, lineWidth: 0.5)
                        }
                        .shadow(color: .black.opacity(0.02), radius: 7.5, y: 8)
                }
            }
            .contentShape(RoundedRectangle(cornerRadius: Radius.r12))
    }
}

#Preview {
    VStack(alignment: .leading, spacing: Space.s16) {
        LinkCard(title: "https://www.musinsa.com/products/1234567") {}
        LinkCard(title: "musinsa.com", size: .small) {}
    }
    .padding(Space.s20)
}
