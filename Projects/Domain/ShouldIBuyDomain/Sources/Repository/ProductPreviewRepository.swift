import Foundation

// MARK: - ProductPreviewRepository

/// 상품 페이지의 메타데이터를 읽는다.
public protocol ProductPreviewRepository: Sendable {

    /// 조회할 수 없으면 오류를 던진다.
    func fetch(url: URL) async throws -> ProductPreview
}
