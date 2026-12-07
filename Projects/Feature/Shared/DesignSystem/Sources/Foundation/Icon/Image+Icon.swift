import SwiftUI
import UIKit

// MARK: - Image + Icon

public extension Image {

    /// UI 아이콘을 정한 크기로 `Image`로 만든다. 탭바 라벨처럼 `Image`만 받고 `frame`이 무시되는 곳에 쓴다. 그 외에는 `IconView`를 쓴다.
    init(icon: Icon, size: IconSize) {
        guard let image = UIImage.icon(icon, size: size) else {
            self.init(icon.rawValue, bundle: .module)
            return
        }

        self.init(uiImage: image)
    }

    /// UI 아이콘을 정한 크기로 키우고 색을 입혀 `Image`로 만든다. 탭바처럼 `foregroundStyle`도 무시되는 곳에서 색을 고정할 때 쓴다.
    init(icon: Icon, size: IconSize, color: Color) {
        guard let image = UIImage.icon(icon, size: size) else {
            self.init(icon.rawValue, bundle: .module)
            return
        }

        self.init(uiImage: image.withTintColor(UIColor(color), renderingMode: .alwaysOriginal))
    }
}

// MARK: - UIImage + Icon

private extension UIImage {

    /// 아이콘 에셋을 정한 크기로 다시 그린다. 에셋의 렌더링 방식(템플릿·원본)은 그대로 둔다.
    static func icon(_ icon: Icon, size: IconSize) -> UIImage? {
        guard let image = UIImage(named: icon.rawValue, in: .module, with: nil) else {
            return nil
        }

        let side = CGSize(width: size.points, height: size.points)
        let resized = UIGraphicsImageRenderer(size: side).image { _ in
            image.draw(in: CGRect(origin: .zero, size: side))
        }
        return resized.withRenderingMode(image.renderingMode)
    }
}
