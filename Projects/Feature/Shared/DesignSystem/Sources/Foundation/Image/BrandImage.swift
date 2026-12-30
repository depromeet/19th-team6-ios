import SwiftUI

// MARK: - BrandImage

/// 사고뭉치 로고와 외곽선이 있는 캐릭터를 원본 크기로 제공한다.
///
/// ```swift
/// BrandImage.wordmark.image.resizable().scaledToFit()
/// ```
public enum BrandImage: String, CaseIterable, Sendable {

    /// 사고뭉치 로고다.
    case wordmark = "brand_wordmark"
    /// 주황 뭉치다.
    case thinking = "character_thinking"
    /// 초록 뭉치다.
    case ok = "character_ok"
    /// 검정 뭉치다.
    case salkka = "character_salkka"
    /// 보라 뭉치다.
    case stop = "character_stop"

    /// 디자인 시스템 번들에서 원본 색상으로 불러온다.
    public var image: Image {
        Image(self.rawValue, bundle: .module)
    }
}

#Preview {
    VStack {
        ForEach(BrandImage.allCases, id: \.self) { asset in
            asset.image.resizable().scaledToFit()
        }
    }
    .background(Color.bgBk)
}
