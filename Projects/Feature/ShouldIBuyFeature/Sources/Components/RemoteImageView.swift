import SwiftUI

import DesignSystem

// MARK: - RemoteImageView

/// 주소의 이미지를 불러와 주어진 자리에 보여 주는 뷰. 주소가 없거나 불러오기 전에는 기본 아이콘을 보여 준다.
/// 그룹 홈에도 같은 뷰가 따로 있다. 공용 위치가 생기면 합친다.
struct RemoteImageView: View {

    /// 이미지 주소.
    let url: URL?

    /// 기본 아이콘.
    var placeholderIcon = Icon.image

    /// 뷰 본문.
    var body: some View {
        Color.bgSecondary
            .overlay {
                AsyncImage(url: self.url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    IconView(self.placeholderIcon, size: .s24)
                        .foregroundStyle(.textIconTertiary)
                }
                // 채우면서 넘친 부분이 주변 버튼의 탭을 가로채지 않게 한다.
                .allowsHitTesting(false)
            }
            .clipped()
    }
}
