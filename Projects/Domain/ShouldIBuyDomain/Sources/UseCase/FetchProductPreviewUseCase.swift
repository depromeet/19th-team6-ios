import Foundation

// MARK: - FetchProductPreviewUseCase

/// 상품 주소에서 미리보기 정보를 조회한다.
public protocol FetchProductPreviewUseCase: Sendable {

    /// 사이트 정보를 얻지 못하면 오류를 전달한다.
    func execute(url: URL) async throws -> ProductPreview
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

    /// 저장소가 읽은 상품 정보를 반환한다.
    public func execute(url: URL) async throws -> ProductPreview {
        try await self.repository.fetch(url: url)
    }
}
