import Foundation
import Testing

import MoongChiNetwork
@testable import UserDataProvider

/// 만료된 토큰으로 보낸 요청이 재발급을 거쳐 어떻게 끝나는지 `APIClient`와 함께 검증한다.
struct ReissuingAccessTokenProviderTests {

    private let expired = AuthTokens(accessToken: "expired", refreshToken: "old-refresh")
    private let renewed = AuthTokens(accessToken: "renewed", refreshToken: "new-refresh")
    private let renewedBody = #"{"data":{"accessToken":"renewed","refreshToken":"new-refresh"}}"#
    private let reissuePath = "/api/v1/auth/reissue"
    private let endpoint = Endpoint<Bool>(path: "/protected")

    /// 저장된 토큰이 유효하면 재발급하지 않는다.
    @Test func validToken() async throws {
        let server = StubAuthServer(validToken: "renewed", reissueReply: .failure(.badURL))
        let client = self.makeClient(server: server, store: InMemoryAuthTokenStore(self.renewed))

        #expect(try await client.send(self.endpoint))
        #expect(server.requestCount(path: self.reissuePath) == 0)
    }

    /// 동시에 거절된 요청들이 재발급 한 번으로 모두 성공하고, 새 토큰 한 쌍이 저장된다.
    @Test func concurrentRequestsReissueOnce() async throws {
        let server = StubAuthServer(validToken: "renewed", reissueReply: .response(status: 200, body: self.renewedBody))
        let store = InMemoryAuthTokenStore(self.expired)
        let client = self.makeClient(server: server, store: store)

        try await withThrowingTaskGroup(of: Bool.self) { group in
            for _ in 0 ..< 10 {
                group.addTask { [endpoint] in try await client.send(endpoint) }
            }
            for try await succeeded in group {
                #expect(succeeded)
            }
        }

        #expect(server.requestCount(path: self.reissuePath) == 1)
        #expect(store.load() == self.renewed)
    }

    /// refreshToken이 거절되면 토큰을 지우고 처음 받은 401을 던진다.
    @Test func rejectedRefreshToken() async throws {
        let reply = StubAuthServer.Reply.response(status: 401, body: #"{"code":"A007","message":""}"#)
        let server = StubAuthServer(validToken: "renewed", reissueReply: reply)
        let store = InMemoryAuthTokenStore(self.expired)
        let client = self.makeClient(server: server, store: store)

        let error = await #expect(throws: NetworkError.self) { try await client.send(self.endpoint) }
        guard case let .server(401, body)? = error else {
            Issue.record("401이 아니다: \(String(describing: error))")
            return
        }

        #expect(body?.code == "A004")
        #expect(store.load() == nil)
    }

    /// 재발급할 때 인터넷이 끊기면 로그인을 유지하고 연결 실패를 던진다.
    @Test func disconnectedWhileReissuing() async throws {
        let server = StubAuthServer(validToken: "renewed", reissueReply: .failure(.notConnectedToInternet))
        let store = InMemoryAuthTokenStore(self.expired)
        let client = self.makeClient(server: server, store: store)

        let error = await #expect(throws: NetworkError.self) { try await client.send(self.endpoint) }
        guard case let .transport(reason)? = error else {
            Issue.record("연결 실패가 아니다: \(String(describing: error))")
            return
        }

        #expect(reason.code == .notConnectedToInternet)
        #expect(store.load() == self.expired)
    }

    /// 재발급을 기다리던 요청이 취소되면 바로 끝나고, 재발급은 마저 진행돼 새 토큰이 저장된다.
    @Test(.timeLimit(.minutes(1))) func cancellationDoesNotStopReissuing() async throws {
        let server = StubAuthServer(
            validToken: "renewed",
            reissueReply: .response(status: 200, body: self.renewedBody),
            reissueDelay: 1
        )
        let store = InMemoryAuthTokenStore(self.expired)
        let client = self.makeClient(server: server, store: store)

        let request = Task { [endpoint] in try await client.send(endpoint) }
        while server.requestCount(path: self.reissuePath) == 0 {
            try await Task.sleep(for: .milliseconds(10))
        }
        request.cancel()

        await #expect(throws: NetworkError.self) { try await request.value }
        #expect(store.load() == self.expired)

        while store.load() == self.expired {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(store.load() == self.renewed)
    }

    /// 새 토큰도 거절되면 더 시도하지 않는다.
    @Test func retriesOnlyOnce() async throws {
        let server = StubAuthServer(validToken: "other", reissueReply: .response(status: 200, body: self.renewedBody))
        let client = self.makeClient(server: server, store: InMemoryAuthTokenStore(self.expired))

        await #expect(throws: NetworkError.self) { try await client.send(self.endpoint) }
        #expect(server.requestCount(path: self.endpoint.path) == 2)
        #expect(server.requestCount(path: self.reissuePath) == 1)
    }

    /// 앱과 같은 방식으로 재발급용 클라이언트와 공용 클라이언트를 잇는다.
    private func makeClient(server: StubAuthServer, store: any AuthTokenStore) -> APIClient {
        let publicClient = APIClient(baseURL: server.baseURL, session: server.session)
        return publicClient.authorized(by: ReissuingAccessTokenProvider(client: publicClient, tokenStore: store))
    }
}
