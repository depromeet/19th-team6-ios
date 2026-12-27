import Foundation

// MARK: - APIClient

/// Endpoint를 받아 서버에 보내고 응답을 읽는 통로. 모든 API에 똑같은 일(주소 만들기, 토큰 붙이기, `{"data": ...}`에서 값 꺼내기, 에러 나누기)을 맡는다.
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

    /// `requiresAuth`인 요청에 붙일 토큰을 주는 곳.
    private let accessTokenProvider: any AccessTokenProvider

    /// 통로를 만든다.
    public init(baseURL: URL, accessTokenProvider: any AccessTokenProvider) {
        self.baseURL = baseURL
        self.accessTokenProvider = accessTokenProvider
    }

    /// `endpoint`를 보내고 응답 `{"data": ...}`의 `data` 값을 돌려준다.
    /// `requiresAuth`인데 토큰이 없으면 헤더 없이 보내고, 서버의 401이 `NetworkError.server`로 온다.
    public func send<Response>(_ endpoint: Endpoint<Response>) async throws(NetworkError) -> Response {
        let request = try await self.makeRequest(for: endpoint)

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await URLSession.shared.data(for: request)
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
}

// MARK: - Response

private extension APIClient {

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
    func makeRequest<Response>(for endpoint: Endpoint<Response>) async throws(NetworkError) -> URLRequest {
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

        if endpoint.requiresAuth, let token = await self.accessTokenProvider.accessToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        return request
    }
}
