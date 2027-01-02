import Network
import UserDomain

// MARK: - RemoteLoginRepository

/// 서버에 로그인하고, 받은 토큰을 다음 요청부터 쓰도록 저장한다.
public struct RemoteLoginRepository: Sendable {

    /// 서버에 요청을 보내는 클라이언트다.
    private let client: APIClient
    /// 로그인한 회원의 토큰을 저장할 곳이다.
    private let tokenStore: any AuthTokenStore

    /// 요청을 보낼 클라이언트와 토큰을 저장할 곳을 받는다.
    public init(client: APIClient, tokenStore: any AuthTokenStore) {
        self.client = client
        self.tokenStore = tokenStore
    }
}

// MARK: - LoginRepository

extension RemoteLoginRepository: LoginRepository {

    /// 토큰을 저장한 뒤에 결과를 돌려준다. 저장하지 못하면 다음 요청을 보낼 수 없어 로그인에 실패한 것으로 본다.
    public func logIn(with credential: SocialCredential) async throws -> LoginResult {
        let response: LoginResponse
        do {
            response = try await self.client.send(AuthAPI.logIn(with: credential))
        } catch {
            // 취소는 로그인 실패가 아니라서 실패 안내를 띄우지 않도록 나눈다.
            guard case let .transport(reason) = error, reason.code == .cancelled else {
                throw error
            }

            throw CancellationError()
        }

        try self.tokenStore.save(response.tokens)
        return response.toDomain()
    }
}
