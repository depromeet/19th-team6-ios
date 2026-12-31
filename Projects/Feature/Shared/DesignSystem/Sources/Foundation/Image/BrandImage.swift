import SwiftUI

// MARK: - BrandImage

/// 사고뭉치 로고를 원본 크기로 제공한다.
///
/// ```swift
/// BrandImage.wordmark.image.resizable().scaledToFit()
/// ```
public enum BrandImage: String, Sendable {

    /// 사고뭉치 로고다.
    case wordmark = "brand_wordmark"

    /// 디자인 시스템 번들에서 원본 색상으로 불러온다.
    public var image: Image {
        Image(self.rawValue, bundle: .module)
    }
}

#Preview {
    BrandImage.wordmark.image
        .resizable()
        .scaledToFit()
        .background(Color.bgBk)
}
