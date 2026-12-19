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

// MARK: - ProductPreviewRepository

/// 상품 페이지의 메타데이터를 읽는다.
public protocol ProductPreviewRepository: Sendable {

    /// 조회할 수 없으면 오류를 던진다.
    func fetch(url: URL) async throws -> ProductPreview
}

// MARK: - FetchProductPreviewUseCase

/// 미리보기 실패가 유효한 주소의 첨부를 막지 않도록 한다.
public protocol FetchProductPreviewUseCase: Sendable {

    /// 사이트 정보를 얻지 못하면 주소만 돌려준다.
    func execute(url: URL) async -> ProductPreview
}

// MARK: - FetchProductPreviewUseCaseImpl

/// 페이지를 조회할 구현을 앱에서 받는다.
public struct FetchProductPreviewUseCaseImpl {

    /// 상품 링크의 메타데이터를 조회한다.
    private let repository: any ProductPreviewRepository

    /// 실제 조회와 테스트용 응답을 교체할 수 있다.
    public init(repository: any ProductPreviewRepository) {
        self.repository = repository
    }
}

// MARK: - FetchProductPreviewUseCase

extension FetchProductPreviewUseCaseImpl: FetchProductPreviewUseCase {

    /// 응답이 없더라도 원래 주소를 보존한다.
    public func execute(url: URL) async -> ProductPreview {
        await (try? self.repository.fetch(url: url)) ?? ProductPreview(url: url)
    }
}
