import Network
import UserDomain

// MARK: - RemoteServiceDocumentRepository

/// 서버가 공개하는 이용약관과 개인정보 처리방침을 가져온다.
public struct RemoteServiceDocumentRepository: Sendable {

    /// 서버에 요청을 보내는 클라이언트다.
    private let client: APIClient

    /// 요청을 보낼 클라이언트를 받는다.
    public init(client: APIClient) {
        self.client = client
    }
}

// MARK: - ServiceDocumentRepository

extension RemoteServiceDocumentRepository: ServiceDocumentRepository {

    /// 서버에서 지금 시행 중인 문서를 가져온다.
    public func fetchDocument(_ kind: ServiceDocument.Kind) async throws -> ServiceDocument {
        let response: TermsResponse = try await self.client.send(TermsAPI.fetchTerms(kind))
        return try response.toDomain()
    }
}
