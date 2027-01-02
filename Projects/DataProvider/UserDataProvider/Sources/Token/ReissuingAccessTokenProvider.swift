import Combine
import Foundation

import Network

// MARK: - ReissuingAccessTokenProvider

/// 로그인한 회원의 토큰을 보관하고 요청에 쓰게 한다. 만료되면 새로 발급받아 바꿔 저장한다.
/// refreshToken은 한 번만 쓸 수 있어서, 여러 요청이 동시에 거절돼도 재발급은 한 번만 보낸다. 앱이 하나만 만들어 같이 쓴다.
///
/// ```swift
/// let publicClient = APIClient(baseURL: baseURL)
/// let provider = ReissuingAccessTokenProvider(client: publicClient, tokenStore: tokenStore)
/// let client = publicClient.authorized(by: provider)
/// ```
public actor ReissuingAccessTokenProvider {

    /// 재발급 요청을 보내는 클라이언트다. 토큰 없이 부르는 API라 토큰 제공자가 없는 것을 쓴다.
    private let client: APIClient
    /// 토큰을 저장하는 곳이다. 저장하고 지우는 일은 모두 여기를 거친다. 토큰을 따로 들고 있으면 둘이 어긋날 수 있어 매번 읽는다.
    private let tokenStore: any AuthTokenStore
    /// 진행 중인 재발급이다. 재발급하고 있지 않으면 `nil`이다.
    private var reissuing: Task<Result<String?, NetworkError>, Never>?
    /// 토큰을 지웠을 때 알리는 곳이다.
    private nonisolated(unsafe) let expirations = PassthroughSubject<Void, Never>()

    /// 재발급을 요청할 클라이언트와 토큰을 저장할 곳을 받는다.
    public init(client: APIClient, tokenStore: any AuthTokenStore) {
        self.client = client
        self.tokenStore = tokenStore
    }

    /// 서버가 재발급을 거절해 다시 로그인해야 할 때마다 내보낸다. 어느 스레드에서 나갈지 정해져 있지 않다.
    nonisolated var expirationPublisher: AnyPublisher<Void, Never> {
        self.expirations.eraseToAnyPublisher()
    }
}

// MARK: - AccessTokenProvider

extension ReissuingAccessTokenProvider: AccessTokenProvider {

    /// 토큰을 읽지 못하면 로그인하지 않은 것으로 본다.
    public func accessToken() -> String? {
        self.storedTokens?.accessToken
    }

    /// 다른 요청이 먼저 재발급을 마쳤으면 그 토큰을 주고, 재발급하는 중이면 그 결과를 기다린다.
    public func renewedAccessToken(replacing rejectedToken: String) async throws(NetworkError) -> String? {
        guard let tokens = self.storedTokens else {
            return nil
        }
        guard tokens.accessToken == rejectedToken else {
            return tokens.accessToken
        }

        // 기다리던 요청이 취소돼도 재발급은 끝까지 마친다. 중간에 끊으면 refreshToken만 쓰고 새 토큰을 잃는다.
        let task = self.reissuing ?? Task { await self.reissue(tokens) }
        self.reissuing = task

        guard let result = await task.valueUnlessCancelled else {
            throw .transport(URLError(.cancelled))
        }

        switch result {
        case let .success(accessToken):
            return accessToken
        case let .failure(error):
            throw error
        }
    }
}

// MARK: - 로그인과 로그아웃

extension ReissuingAccessTokenProvider {

    /// 토큰이 남아 있는지. 읽지 못하면 없는 것으로 본다.
    nonisolated var hasTokens: Bool {
        (try? self.tokenStore.load()) != nil
    }

    /// 로그인해서 받은 토큰을 저장한다. 다음 요청부터 이 토큰을 쓴다.
    func save(_ tokens: AuthTokens) throws {
        try self.tokenStore.save(tokens)
    }

    /// 로그아웃할 때 토큰을 지운다. 만료된 것이 아니라서 `expirationPublisher`로 알리지 않는다.
    func deleteTokens() throws {
        try self.tokenStore.delete()
    }
}

// MARK: - 재발급

private extension ReissuingAccessTokenProvider {

    /// 지금 저장된 토큰. 로그인하지 않았거나 읽지 못하면 `nil`이다.
    var storedTokens: AuthTokens? {
        try? self.tokenStore.load()
    }

    /// 새 토큰을 받아 저장하고 그 accessToken을 돌려준다. 서버가 refreshToken을 거절하면 토큰을 지우고 `nil`을 돌려준다.
    /// 통신 실패처럼 거절이 아닌 이유면 토큰을 그대로 두고 실패를 돌려준다.
    func reissue(_ tokens: AuthTokens) async -> Result<String?, NetworkError> {
        defer { self.reissuing = nil }

        do {
            let response: TokenResponse = try await self.client.send(AuthAPI.reissue(refreshToken: tokens.refreshToken))
            // 기다리는 동안 다시 로그인했거나 로그아웃했으면 그 상태를 덮어쓰지 않는다.
            guard self.storedTokens == tokens else {
                return .success(self.storedTokens?.accessToken)
            }

            // 저장하지 못해도 받은 토큰으로 이번 요청은 마칠 수 있다.
            try? self.tokenStore.save(response.tokens)
            return .success(response.accessToken)
        } catch {
            guard case .server(401, _) = error else {
                return .failure(error)
            }
            guard self.storedTokens == tokens else {
                return .success(self.storedTokens?.accessToken)
            }

            try? self.tokenStore.delete()
            self.expirations.send()
            return .success(nil)
        }
    }
}

// MARK: - 취소할 수 있는 기다림

private extension Task where Failure == Never {

    /// 결과를 기다리다가, 기다리는 쪽이 취소되면 바로 `nil`을 돌려준다. `value`와 달리 작업이 끝날 때까지 붙잡히지 않고, 작업은 계속된다.
    var valueUnlessCancelled: Success? {
        get async {
            let values = AsyncStream<Success> { continuation in
                Task<Void, Never> {
                    await continuation.yield(self.value)
                    continuation.finish()
                }
            }
            return await values.first { _ in true }
        }
    }
}
