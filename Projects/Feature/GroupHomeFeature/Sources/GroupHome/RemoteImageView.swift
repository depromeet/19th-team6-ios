import SwiftUI

import DesignSystem

// MARK: - RemoteImageView

/// 주소의 이미지를 불러와 주어진 자리에 보여 주는 뷰. 주소가 없거나 불러오기 전에는 기본 아이콘을 보여 준다.
struct RemoteImageView: View {

    /// 이미지 주소.
    let url: URL?

    /// 기본 아이콘.
    var placeholderIcon = Icon.image

    /// 이미지를 자리에 맞추는 방식. `.fit`이면 잘리지 않게 맞추고 배경과 곱하기 합성한다.
    var contentMode = ContentMode.fill

    /// 뷰 본문.
    var body: some View {
        Color.bgSecondary
            .overlay {
                AsyncImage(url: self.url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: self.contentMode)
                        .blendMode(self.contentMode == .fit ? .multiply : .normal)
                } placeholder: {
                    IconView(self.placeholderIcon, size: .s24)
                        .foregroundStyle(.textIconTertiary)
                }
            }
            .clipped()
    }
}

#Preview {
    HStack(spacing: .s16) {
        RemoteImageView(url: URL(string: "https://picsum.photos/seed/remote/200/200"))
            .frame(width: 80, height: 80)
        RemoteImageView(url: nil, placeholderIcon: .people)
            .frame(width: 80, height: 80)
    }
}
