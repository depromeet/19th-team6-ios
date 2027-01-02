import Combine

import Network
import UserDomain

// MARK: - RemoteLoginRepository

/// 서버에 로그인하고, 받은 토큰을 다음 요청부터 쓰도록 저장한다.
public struct RemoteLoginRepository: Sendable {

    /// 로그인 요청을 보내는 클라이언트다.
    private let client: APIClient
    /// 로그인한 회원의 토큰을 저장할 곳이다.
    private let tokenStore: any AuthTokenStore
    /// 저장한 토큰을 요청에 쓰고, 더 쓸 수 없게 되면 알려 주는 곳이다.
    private let tokenProvider: ReissuingAccessTokenProvider
    /// 로그인한 회원이 가입을 마쳤는지 기록할 곳이다.
    private let completionRecord: SignUpCompletionRecord

    /// `tokenProvider`에는 같은 `tokenStore`를 쓰는 것을 넘긴다.
    public init(
        client: APIClient,
        tokenStore: any AuthTokenStore,
        tokenProvider: ReissuingAccessTokenProvider,
        completionRecord: SignUpCompletionRecord
    ) {
        self.client = client
        self.tokenStore = tokenStore
        self.tokenProvider = tokenProvider
        self.completionRecord = completionRecord
    }
}

// MARK: - LoginRepository

extension RemoteLoginRepository: LoginRepository {

    /// 토큰을 읽지 못하면 남은 로그인이 없는 것으로 본다.
    public var hasSavedLogin: Bool {
        self.completionRecord.isCompleted && (try? self.tokenStore.load()) != nil
    }

    /// 서버가 재발급을 거절해 토큰을 지웠을 때 내보낸다.
    public var loginExpirationPublisher: AnyPublisher<Void, Never> {
        self.tokenProvider.expirationPublisher
    }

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

        let result = response.toDomain()
        // 토큰을 먼저 바꾸면, 그 사이에 앱이 꺼졌을 때 앞사람의 가입 기록으로 홈이 열릴 수 있다.
        self.completionRecord.update(isCompleted: false)
        try self.tokenStore.save(response.tokens)
        self.completionRecord.update(isCompleted: result == .signedUp)
        return result
    }
}
