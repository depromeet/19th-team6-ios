// MARK: - ServiceDocumentRepository

/// 서비스가 공개하는 문서를 조회한다. 로그인하지 않아도 쓸 수 있다.
public protocol ServiceDocumentRepository: Sendable {

    /// 지금 시행 중인 문서의 전문을 가져온다.
    func fetchDocument(_ kind: ServiceDocument.Kind) async throws -> ServiceDocument
}
