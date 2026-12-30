import SwiftUI

import DesignSystem

// MARK: - ShouldIBuyEmptyCardView

/// 보고 있는 탭에 살까말까가 없을 때 보여 주는 카드. 글을 올리는 버튼이 있다.
struct ShouldIBuyEmptyCardView: View {

    /// "살까말까 올리기"를 눌렀을 때 할 일.
    let onUpload: () -> Void

    /// 뷰 본문.
    var body: some View {
        VStack(spacing: 0) {
            CharacterThumbnail(size: .s112)
                .frame(height: Layout.characterAreaHeight)
            VStack(spacing: .s4) {
                Text("아직 올라온 살까말까가 없어요")
                    .typography(.body3, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                Text("고민되는 물건이 있으면 먼저 물어보세요")
                    .typography(.caption2)
                    .foregroundStyle(.textIconSecondary)
            }
            .lineLimit(1)
            .padding(.top, .s12)
            Spacer(minLength: 0)
            self.uploadButton
        }
        .padding(.horizontal, .s16)
        .padding(.bottom, .s20)
        .frame(width: Layout.cardSize.width, height: Layout.cardSize.height)
        .background {
            RoundedRectangle(cornerRadius: .r20)
                .fill(.bgWt)
                .shadow(color: .black.opacity(Layout.shadowOpacity), radius: Layout.shadowRadius, y: Layout.shadowY)
        }
    }

    /// 살까말까 올리기 버튼.
    private var uploadButton: some View {
        Button(action: self.onUpload) {
            Text("살까말까 올리기")
                .typography(.caption1, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
                .padding(.vertical, .s12)
                .frame(maxWidth: .infinity)
                .background(.bgPrimary, in: .rect(cornerRadius: .r8))
                .contentShape(.rect(cornerRadius: .r8))
        }
        .buttonStyle(.dsPlain)
    }
}

// MARK: - Layout

/// 글 없음 카드의 Figma 값.
private enum Layout {

    static let cardSize = CGSize(width: 280, height: 366)
    static let characterAreaHeight: CGFloat = 210

    static let shadowOpacity: Double = 0.08
    static let shadowRadius: CGFloat = 8
    static let shadowY: CGFloat = 2
}

#Preview {
    ShouldIBuyEmptyCardView {}
        .padding(.s32)
        .background(.bgSecondary)
}
