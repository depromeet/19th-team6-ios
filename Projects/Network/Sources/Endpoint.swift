import Foundation

// MARK: - Endpoint

/// API 하나를 어떻게 부르는지 적은 명세서. 스스로 보내지 않고, `APIClient.send(_:)`에 넘기면 보내진다.
/// `Response`에는 응답 `{"data": ...}`의 `data` 값 모양을 적는다. 값이 없는 API면 `EmptyResponse`를 적는다.
/// Endpoint를 만드는 이름은 부르는 곳에서 무엇을 하는지 보이게 동작 + 대상으로 짓는다. 예: `fetchCategories`, `addTransaction`.
///
/// ```swift
/// enum TransactionAPI {
///     static func fetchMonthlyTransactions(year: Int, month: Int) -> Endpoint<MonthlyTransactionsResponse> {
///         Endpoint(
///             path: "/api/v1/transactions",
///             queryItems: [
///                 URLQueryItem(name: "year", value: String(year)),
///                 URLQueryItem(name: "month", value: String(month))
///             ]
///         )
///     }
/// }
///
/// // 명세서를 만들기만 해서는 보내지 않는다. `send`가 보낸다.
/// // 받는 쪽에 응답 타입을 적어, 부르는 곳에서 무엇이 오는지 보이게 한다. Endpoint의 타입과 다르면 컴파일되지 않는다.
/// let endpoint = TransactionAPI.fetchMonthlyTransactions(year: 2026, month: 12)
/// let response: MonthlyTransactionsResponse = try await client.send(endpoint)
/// ```
public struct Endpoint<Response: Decodable & Sendable>: Sendable {

    /// base URL 뒤에 붙는 경로. 예: `/api/v1/categories`.
    public let path: String

    /// HTTP 메서드.
    public let method: HTTPMethod

    /// 주소 뒤에 붙는 쿼리. 없으면 빈 배열이다.
    public let queryItems: [URLQueryItem]

    /// JSON으로 바꿔 보낼 바디. 바디가 없는 요청이면 `nil`이다.
    public let body: (any Encodable & Sendable)?

    /// `Authorization` 헤더에 토큰을 붙일지. 로그인과 토큰 재발급처럼 토큰 없이 부르는 API만 `false`다.
    public let requiresAuth: Bool

    /// 명세서를 만든다.
    public init(
        path: String,
        method: HTTPMethod = .get,
        queryItems: [URLQueryItem] = [],
        body: (any Encodable & Sendable)? = nil,
        requiresAuth: Bool = true
    ) {
        self.path = path
        self.method = method
        self.queryItems = queryItems
        self.body = body
        self.requiresAuth = requiresAuth
    }
}

// MARK: - EmptyResponse

/// 응답 `data`에 쓸 값이 없는 API(삭제 등)의 `Response` 자리에 넣는다. 서버가 주는 `{"data": null}`을 성공으로 읽는다.
///
/// ```swift
/// let endpoint = Endpoint<EmptyResponse>(path: "/api/v1/transactions/\(id)", method: .delete)
/// _ = try await client.send(endpoint)
/// ```
public struct EmptyResponse: Decodable, Sendable {}

// MARK: - HTTPMethod

/// 요청의 HTTP 메서드. `rawValue`를 `URLRequest.httpMethod`에 그대로 넣는다.
public enum HTTPMethod: String, Sendable {

    /// 조회.
    case get = "GET"

    /// 새로 만들기.
    case post = "POST"

    /// 통째로 바꾸기.
    case put = "PUT"

    /// 일부만 바꾸기.
    case patch = "PATCH"

    /// 지우기.
    case delete = "DELETE"
}
