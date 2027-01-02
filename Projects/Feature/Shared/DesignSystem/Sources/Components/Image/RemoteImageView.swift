import SwiftUI

// MARK: - RemoteImageView

/// 주소의 이미지를 불러와 주어진 자리에 보여 주는 뷰. 주소가 없거나 불러오기 전에는 기본 아이콘을 보여 준다.
///
/// ```swift
/// RemoteImageView(url: url)
///     .frame(width: 72, height: 72)
///     .clipShape(.rect(cornerRadius: .r8))
/// ```
public struct RemoteImageView: View {

    /// 이미지 주소.
    let url: URL?

    /// 기본 아이콘.
    var placeholderIcon = Icon.image

    /// 이미지를 자리에 맞추는 방식. `.fit`이면 잘리지 않게 맞추고 배경과 곱하기 합성한다.
    var contentMode = ContentMode.fill

    /// 자리 표시로 가려졌는지 알려 주는 환경 값.
    @Environment(\.redactionReasons) private var redactionReasons

    /// 주소, 기본 아이콘, 맞추는 방식을 받아 만든다.
    public init(url: URL?, placeholderIcon: Icon = .image, contentMode: ContentMode = .fill) {
        self.url = url
        self.placeholderIcon = placeholderIcon
        self.contentMode = contentMode
    }

    /// 뷰 본문. 자리 표시로 가려졌으면 이미지를 받지 않고 회색 바탕만 보여 준다.
    public var body: some View {
        if self.redactionReasons.contains(.placeholder) {
            Color.bgTertiary
        } else {
            self.remoteImage
        }
    }

    /// 주소에서 불러온 이미지. 불러오기 전에는 기본 아이콘이다.
    private var remoteImage: some View {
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
                // 채우면서 넘친 부분이 주변 버튼의 탭을 가로채지 않게 한다.
                .allowsHitTesting(false)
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
