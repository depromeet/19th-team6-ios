import Foundation
import LinkPresentation
import UniformTypeIdentifiers

import ShouldIBuyDomain

// MARK: - LinkPresentationPreviewRepository

/// iOS에서 상품 페이지의 제목과 이미지를 가져온다.
public struct LinkPresentationPreviewRepository {

    /// 요청마다 독립된 제공자를 사용한다.
    public init() {}
}

// MARK: - ProductPreviewRepository

extension LinkPresentationPreviewRepository: ProductPreviewRepository {

    /// 취소 시 네트워크 요청도 중단한다.
    @MainActor
    public func fetch(url: URL) async throws -> ProductPreview {
        let provider = LPMetadataProvider()
        provider.timeout = 5
        let cancel: @MainActor @Sendable () -> Void = { provider.cancel() }
        let metadata = try await withTaskCancellationHandler {
            try await provider.startFetchingMetadata(for: url)
        } onCancel: {
            Task { @MainActor in cancel() }
        }
        try Task.checkCancellation()
        guard let image = metadata.imageProvider else {
            return ProductPreview(url: url, title: metadata.title)
        }
        let data: Data? = await withCheckedContinuation { continuation in
            image.loadDataRepresentation(forTypeIdentifier: UTType.image.identifier) { data, _ in
                continuation.resume(returning: data)
            }
        }
        try Task.checkCancellation()
        return ProductPreview(url: url, title: metadata.title, image: data)
    }
}
