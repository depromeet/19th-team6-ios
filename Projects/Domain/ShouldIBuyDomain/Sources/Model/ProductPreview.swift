import Foundation

// MARK: - ProductPreview

/// 상품 페이지가 공개한 제목과 대표 사진이다.
public struct ProductPreview: Sendable {

    /// 작성자가 입력한 주소다.
    public let url: URL
    /// 페이지에서 제목을 제공하지 않으면 nil이다.
    public let title: String?
    /// 사진을 불러오지 못하면 nil이다.
    public let image: Data?

    /// 일부 정보가 없는 페이지도 주소를 보여 줄 수 있다.
    public init(url: URL, title: String? = nil, image: Data? = nil) {
        self.url = url
        self.title = title
        self.image = image
    }
}
