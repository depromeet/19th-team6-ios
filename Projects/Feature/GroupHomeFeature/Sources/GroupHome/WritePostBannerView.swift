import SwiftUI

import DesignSystem

// MARK: - WritePostBannerView

/// Figma `home_banner`(Info). 새 고민을 올려 보라고 권하는 배너. 그룹 글과 내 고민 탭에서 똑같이 보인다.
struct WritePostBannerView: View {

    // TODO: 플로팅 버튼(#57)의 + 메뉴가 생기면 배너를 누를 때 그 메뉴를 연다.
    /// 뷰 본문.
    var body: some View {
        VStack(alignment: .leading, spacing: .s2) {
            Text("고민되는 게 있나요?")
                .typography(.caption2, weight: .medium)
                .foregroundStyle(.textIconSecondary)
            Text("새 고민을 올려보세요")
                .typography(.caption1, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
        }
        .lineLimit(1)
        .padding(.horizontal, .s16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: Layout.height)
        .accessibilityElement(children: .combine)
        .background(alignment: .topTrailing) {
            self.character
        }
        .background(.bgWt)
        .clipShape(.rect(cornerRadius: .r12))
        .shadow(color: .black.opacity(Layout.shadowOpacity), radius: Layout.shadowRadius, y: Layout.shadowY)
    }

    /// 오른쪽 아래로 넘쳐 잘리는 흐린 뭉치. 원본 그림을 좌우로 뒤집어 글자 쪽을 보게 한다.
    private var character: some View {
        Image("banner_moongchi_wonder", bundle: .module)
            .scaleEffect(x: -1)
            .frame(width: Layout.characterAreaSize, height: Layout.characterAreaSize)
            .opacity(Layout.characterOpacity)
            .offset(x: Layout.characterOffset.width, y: Layout.characterOffset.height)
            .accessibilityHidden(true)
    }
}

// MARK: - Layout

/// 새 고민 권유 배너의 Figma 값.
private enum Layout {

    static let height: CGFloat = 86
    static let characterAreaSize: CGFloat = 140
    static let characterOffset = CGSize(width: 20, height: 16)

    static let characterOpacity: Double = 0.3
    static let shadowOpacity: Double = 0.04
    static let shadowRadius: CGFloat = 8
    static let shadowY: CGFloat = 4
}

#Preview {
    WritePostBannerView()
        .padding(.s16)
        .background(.bgSecondary)
}
