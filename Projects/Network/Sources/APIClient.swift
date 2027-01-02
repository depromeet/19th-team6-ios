import Foundation

// MARK: - APIClient

/// Endpoint를 받아 서버에 보내고 응답을 읽는 통로. 모든 API에 똑같은 일을 맡는다.
/// 주소 만들기, 토큰 붙이기, 토큰이 거절되면 다시 보내기, `{"data": ...}`에서 값 꺼내기, 에러 나누기다.
///
/// ```swift
/// let client = APIClient(
///     baseURL: URL(string: "https://sago-moongchi.com")!,
///     accessTokenProvider: FixedAccessTokenProvider(token: token)
/// )
/// let categories = try await client.send(Endpoint<CategoryListResponse>(path: "/api/v1/categories"))
/// ```
public struct APIClient: Sendable {

    /// 모든 Endpoint의 `path`가 붙는 서버 주소.
    private let baseURL: URL

    /// `requiresAuth`인 요청에 붙일 토큰을 주는 곳. 로그인과 재발급처럼 토큰 없이 부르는 API만 보내는 통로면 `nil`이다.
    private let accessTokenProvider: (any AccessTokenProvider)?

    /// 요청을 실제로 보내는 세션.
    private let session: URLSession

    /// 통로를 만든다. `session`은 테스트에서 서버 대신 답할 때만 바꾼다.
    public init(
        baseURL: URL,
        accessTokenProvider: (any AccessTokenProvider)? = nil,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.accessTokenProvider = accessTokenProvider
        self.session = session
    }

    /// 같은 서버에 `provider`의 토큰을 붙여 보내는 통로를 만든다.
    public func authorized(by provider: any AccessTokenProvider) -> APIClient {
        APIClient(baseURL: self.baseURL, accessTokenProvider: provider, session: self.session)
    }

    /// `endpoint`를 보내고 응답 `{"data": ...}`의 `data` 값을 돌려준다.
    /// `requiresAuth`인데 토큰이 없으면 헤더 없이 보내고, 서버의 401이 `NetworkError.server`로 온다.
    /// 보낸 토큰이 401로 거절되면 새 토큰을 받아 한 번만 다시 보낸다. 새 토큰이 없으면 처음 받은 401을 던진다.
    public func send<Response>(_ endpoint: Endpoint<Response>) async throws(NetworkError) -> Response {
        let token = await endpoint.requiresAuth ? self.accessTokenProvider?.accessToken() : nil

        do {
            return try await self.send(endpoint, accessToken: token)
        } catch {
            guard case .server(401, _) = error,
                  let token,
                  let newToken = try await self.accessTokenProvider?.renewedAccessToken(replacing: token) else {
                throw error
            }

            return try await self.send(endpoint, accessToken: newToken)
        }
    }
}

// MARK: - Response

private extension APIClient {

    /// `accessToken`을 붙여 한 번 보내고 응답을 읽는다. 토큰이 `nil`이면 헤더 없이 보낸다.
    func send<Response>(
        _ endpoint: Endpoint<Response>,
        accessToken: String?
    ) async throws(NetworkError) -> Response {
        let request = try self.makeRequest(for: endpoint, accessToken: accessToken)

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await self.session.data(for: request)
        } catch let error as URLError {
            throw .transport(error)
        } catch {
            throw .transport(URLError(.unknown))
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw .transport(URLError(.badServerResponse))
        }

        guard (200 ..< 300).contains(httpResponse.statusCode) else {
            let errorBody = try? JSONDecoder().decode(ErrorBody.self, from: data)
            throw .server(statusCode: httpResponse.statusCode, body: errorBody)
        }

        do {
            return try Self.makeDecoder().decode(SuccessBody<Response>.self, from: data).data
        } catch let error as DecodingError {
            throw .decoding(error)
        } catch {
            throw .decoding(.dataCorrupted(.init(codingPath: [], debugDescription: "\(error)")))
        }
    }

    /// 성공 응답을 읽는 디코더. 시간대가 붙은 시각을 `Date`로 읽는다. 예: `"2026-12-20T04:48:05+09:00"`
    static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}

// MARK: - Request

private extension APIClient {

    /// Endpoint를 주소, 메서드, 헤더, 바디가 채워진 `URLRequest`로 바꾼다.
    func makeRequest(
        for endpoint: Endpoint<some Decodable & Sendable>,
        accessToken: String?
    ) throws(NetworkError) -> URLRequest {
        var url = self.baseURL.appending(path: endpoint.path)
        if !endpoint.queryItems.isEmpty {
            url.append(queryItems: endpoint.queryItems)
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if let body = endpoint.body {
            guard let encoded = try? JSONEncoder().encode(body) else {
                throw .invalidRequest
            }

            request.httpBody = encoded
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        if let accessToken {
            request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        }

        return request
    }
}
