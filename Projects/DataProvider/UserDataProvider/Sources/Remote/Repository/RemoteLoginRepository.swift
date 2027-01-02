import Combine

import Network
import UserDomain

// MARK: - RemoteLoginRepository

/// 서버에 로그인하고, 받은 토큰을 다음 요청부터 쓰도록 저장한다.
public struct RemoteLoginRepository: Sendable {

    /// 로그인과 로그아웃 요청을 보내는 클라이언트다. 로그아웃에는 `tokenProvider`의 토큰을 붙인다.
    private let client: APIClient
    /// 로그인한 회원의 토큰을 보관하고, 더 쓸 수 없게 되면 알려 주는 곳이다.
    private let tokenProvider: ReissuingAccessTokenProvider
    /// 로그인한 회원이 가입을 마쳤는지 기록할 곳이다.
    private let completionRecord: SignUpCompletionRecord

    /// `tokenProvider`에는 앱의 다른 요청과 함께 쓰는 것을 넘긴다. `client`의 토큰은 늘 여기서 가져온다.
    /// `completionRecord`는 테스트에서만 앱의 기록과 나누려고 넘긴다.
    public init(
        client: APIClient,
        tokenProvider: ReissuingAccessTokenProvider,
        completionRecord: SignUpCompletionRecord = SignUpCompletionRecord()
    ) {
        self.client = client.authorized(by: tokenProvider)
        self.tokenProvider = tokenProvider
        self.completionRecord = completionRecord
    }
}

// MARK: - LoginRepository

extension RemoteLoginRepository: LoginRepository {

    /// 토큰을 읽지 못하면 남은 로그인이 없는 것으로 본다.
    public var hasSavedLogin: Bool {
        self.completionRecord.isCompleted && self.tokenProvider.hasTokens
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
        try await self.tokenProvider.save(response.tokens)
        self.completionRecord.update(isCompleted: result == .signedUp)
        return result
    }

    /// 서버에 저장된 뒤에 부르므로 기기에만 남긴다.
    public func completeSignUp() {
        self.completionRecord.update(isCompleted: true)
    }

    /// 토큰이 있어야 서버에 알릴 수 있어서, 서버에 먼저 알리고 기기에서 지운다.
    public func logOut() async {
        await self.notifyLogOut()
        self.completionRecord.update(isCompleted: false)
        // 지우지 못해도 가입 기록이 없어 다음에는 로그인부터 시작하고, 다시 로그인하면 덮어쓴다.
        try? await self.tokenProvider.deleteTokens()
    }
}

// MARK: - 로그아웃

private extension RemoteLoginRepository {

    /// 서버에 로그아웃을 알린다. 실패하거나 늦어져도 로그아웃을 막지 않도록 잠깐만 기다린다.
    func notifyLogOut() async {
        await withTaskGroup(of: Void.self) { group in
            group.addTask { _ = try? await self.client.send(AuthAPI.logOut()) }
            group.addTask { try? await Task.sleep(for: .seconds(3)) }
            await group.next()
            group.cancelAll()
        }
    }
}
