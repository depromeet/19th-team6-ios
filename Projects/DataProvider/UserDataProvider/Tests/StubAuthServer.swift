import Foundation
import Synchronization

// MARK: - StubAuthServer

/// 테스트에서 서버 대신 답한다. `validToken`을 붙인 요청만 받아들이고, 재발급과 카카오 로그인에는 정해 둔 답을 준다.
/// 테스트를 동시에 돌려도 섞이지 않게 서버마다 주소가 다르다.
final class StubAuthServer: Sendable {

    /// 서버가 주는 답이다.
    enum Reply: Sendable {

        case response(status: Int, body: String)
        case failure(URLError.Code)
    }

    /// 이 서버의 주소다.
    let baseURL = URL(string: "https://\(UUID().uuidString.lowercased()).test")!
    /// 이 서버로 요청을 보내는 세션이다.
    let session: URLSession
    /// 받은 요청의 경로를 받은 순서대로 담는다.
    private let receivedPaths = Mutex<[String]>([])

    /// 받아들일 accessToken과 로그인, 재발급 요청에 줄 답을 정한다. 테스트에서 부르지 않을 요청은 답을 생략한다.
    /// `reissueDelay`는 재발급에 늦게 답하는 서버를 흉내 낼 때 쓴다.
    init(
        validToken: String,
        loginReply: Reply = .failure(.badURL),
        reissueReply: Reply = .failure(.badURL),
        reissueDelay: TimeInterval = 0
    ) {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        self.session = URLSession(configuration: configuration)

        StubURLProtocol.register(host: self.baseURL.host() ?? "") { [weak self] request in
            let path = request.url?.path() ?? ""
            self?.receivedPaths.withLock { $0.append(path) }
            switch path {
            case "/api/v1/auth/kakao":
                return loginReply
            case "/api/v1/auth/reissue":
                Thread.sleep(forTimeInterval: reissueDelay)
                return reissueReply
            default:
                break
            }

            let isValid = request.value(forHTTPHeaderField: "Authorization") == "Bearer \(validToken)"
            return isValid
                ? .response(status: 200, body: #"{"data":true}"#)
                : .response(status: 401, body: #"{"code":"A004","message":"인증이 필요합니다."}"#)
        }
    }

    /// 이 경로로 받은 요청의 수다.
    func requestCount(path: String) -> Int {
        self.receivedPaths.withLock { paths in paths.filter { $0 == path }.count }
    }
}

// MARK: - StubURLProtocol

/// 요청을 네트워크로 내보내지 않고 주소에 맞는 `StubAuthServer`의 답을 돌려준다.
private final class StubURLProtocol: URLProtocol {

    typealias Handler = @Sendable (URLRequest) -> StubAuthServer.Reply

    /// 서버 주소마다 답을 정하는 함수다.
    private static let handlers = Mutex<[String: Handler]>([:])

    static func register(host: String, handler: @escaping Handler) {
        self.handlers.withLock { $0[host] = handler }
    }

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        let host = self.request.url?.host() ?? ""
        let handler = Self.handlers.withLock { $0[host] }

        switch handler?(self.request) ?? .failure(.cannotFindHost) {
        case let .response(status, body):
            let response = HTTPURLResponse(
                url: self.request.url!,
                statusCode: status,
                httpVersion: nil,
                headerFields: nil
            )!
            self.client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            self.client?.urlProtocol(self, didLoad: Data(body.utf8))
            self.client?.urlProtocolDidFinishLoading(self)
        case let .failure(code):
            self.client?.urlProtocol(self, didFailWithError: URLError(code))
        }
    }

    override func stopLoading() {}
}
