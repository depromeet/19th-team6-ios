import Foundation
import Testing

import MoongChiNetwork
@testable import UserDataProvider
import UserDomain

/// 로그인한 뒤 앱을 다시 켰을 때 로그인이 이어지는지 검증한다.
struct RemoteLoginRepositoryTests {

    private let store = InMemoryAuthTokenStore(nil)
    private let record = SignUpCompletionRecord(suiteName: UUID().uuidString)

    /// 가입을 마친 회원의 로그인은 이어진다.
    @Test func signedUpMember() async throws {
        let repository = self.makeRepository(server: self.makeServer(isNewMember: false))

        #expect(!repository.hasSavedLogin)
        #expect(try await repository.logIn(with: .kakao(accessToken: "kakao")) == .signedUp)
        #expect(self.store.load() == AuthTokens(accessToken: "access", refreshToken: "refresh"))
        #expect(repository.hasSavedLogin)
    }

    /// 가입하다 그만둔 회원은 토큰이 있어도 로그인부터 다시 한다. 같은 기기에서 앞사람이 가입을 마쳤어도 같다.
    @Test func unfinishedSignUp() async throws {
        self.record.update(isCompleted: true)
        let repository = self.makeRepository(server: self.makeServer(isNewMember: true))

        #expect(try await repository.logIn(with: .kakao(accessToken: "kakao")) == .signUpRequired)
        #expect(self.store.load() != nil)
        #expect(!repository.hasSavedLogin)
    }

    /// 가입을 마치면 다음에 앱을 켤 때 로그인이 이어진다.
    @Test func completedSignUp() async throws {
        let repository = self.makeRepository(server: self.makeServer(isNewMember: true))
        _ = try await repository.logIn(with: .kakao(accessToken: "kakao"))

        repository.completeSignUp()

        #expect(repository.hasSavedLogin)
    }

    /// 앱을 다시 설치하면 Keychain에 토큰이 남아 있어도 로그인부터 시작한다.
    @Test func reinstalled() {
        self.store.save(AuthTokens(accessToken: "access", refreshToken: "refresh"))

        #expect(!self.makeRepository(server: self.makeServer(isNewMember: false)).hasSavedLogin)
    }

    /// 재발급이 거절되면 만료를 한 번 알리고, 남은 로그인이 없어진다.
    @Test func expiration() async throws {
        let server = StubAuthServer(validToken: "other", reissueReply: .response(status: 401, body: "{}"))
        self.store.save(AuthTokens(accessToken: "expired", refreshToken: "refresh"))
        self.record.update(isCompleted: true)
        let provider = self.makeProvider(server: server)
        let repository = self.makeRepository(server: server, provider: provider)
        let client = APIClient(baseURL: server.baseURL, session: server.session).authorized(by: provider)

        await confirmation { expired in
            let cancellable = repository.loginExpirationPublisher.sink { expired() }
            await #expect(throws: NetworkError.self) { try await client.send(Endpoint<Bool>(path: "/protected")) }
            cancellable.cancel()
        }
        #expect(!repository.hasSavedLogin)
    }

    /// 로그아웃하면 서버에 알리고, 기기에 남은 로그인을 지운다.
    @Test func logOut() async throws {
        let server = self.makeServer(isNewMember: false)
        let repository = self.makeRepository(server: server)
        _ = try await repository.logIn(with: .kakao(accessToken: "kakao"))

        await repository.logOut()

        #expect(server.requestCount(path: "/api/v1/members/me/logout") == 1)
        #expect(self.store.load() == nil)
        #expect(!repository.hasSavedLogin)
    }

    /// 인터넷이 끊겨 서버에 알리지 못해도 기기에서는 로그아웃된다.
    @Test func logOutWhileDisconnected() async {
        let server = StubAuthServer(validToken: "other", reissueReply: .failure(.notConnectedToInternet))
        self.store.save(AuthTokens(accessToken: "access", refreshToken: "refresh"))
        self.record.update(isCompleted: true)
        let repository = self.makeRepository(server: server)

        await repository.logOut()

        #expect(self.store.load() == nil)
        #expect(!repository.hasSavedLogin)
    }

    /// 로그인에 성공하는 서버를 만든다.
    private func makeServer(isNewMember: Bool) -> StubAuthServer {
        let body = #"{"data":{"accessToken":"access","refreshToken":"refresh","isNewMember":\#(isNewMember)}}"#
        return StubAuthServer(validToken: "access", loginReply: .response(status: 200, body: body))
    }

    /// 테스트의 저장소를 쓰는 토큰 제공자를 만든다.
    private func makeProvider(server: StubAuthServer) -> ReissuingAccessTokenProvider {
        ReissuingAccessTokenProvider(
            client: APIClient(baseURL: server.baseURL, session: server.session),
            tokenStore: self.store
        )
    }

    /// `provider`를 생략하면 새로 만들어 쓴다.
    private func makeRepository(
        server: StubAuthServer,
        provider: ReissuingAccessTokenProvider? = nil
    ) -> RemoteLoginRepository {
        RemoteLoginRepository(
            client: APIClient(baseURL: server.baseURL, session: server.session),
            tokenProvider: provider ?? self.makeProvider(server: server),
            completionRecord: self.record
        )
    }
}
