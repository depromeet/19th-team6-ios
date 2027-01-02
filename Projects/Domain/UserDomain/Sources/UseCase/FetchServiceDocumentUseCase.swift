// MARK: - FetchServiceDocumentUseCase

/// 이용약관이나 개인정보 처리방침의 전문을 조회한다.
public protocol FetchServiceDocumentUseCase: Sendable {

    /// 종류에 맞는 문서를 가져온다.
    func execute(_ kind: ServiceDocument.Kind) async throws -> ServiceDocument
}

// MARK: - FetchServiceDocumentUseCaseImpl

/// 문서 저장소에 조회를 요청한다.
public struct FetchServiceDocumentUseCaseImpl: Sendable {

    /// 데모에서는 모의 저장소를 사용한다.
    private let repository: any ServiceDocumentRepository

    /// 문서를 조회할 저장소를 받는다.
    public init(repository: any ServiceDocumentRepository) {
        self.repository = repository
    }
}

// MARK: - FetchServiceDocumentUseCase

extension FetchServiceDocumentUseCaseImpl: FetchServiceDocumentUseCase {

    /// 저장소가 준 문서를 그대로 전달한다.
    public func execute(_ kind: ServiceDocument.Kind) async throws -> ServiceDocument {
        try await self.repository.fetchDocument(kind)
    }
}
