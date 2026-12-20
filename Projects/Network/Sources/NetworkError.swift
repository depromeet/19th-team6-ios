import Foundation

// MARK: - NetworkError

/// `APIClient.send(_:)`가 던지는 실패. 어디서 실패했는지에 따라 나눈다.
public enum NetworkError: Error {

    /// Endpoint로 요청을 만들지 못했다. 경로가 주소가 되지 않거나 바디를 JSON으로 바꾸지 못한 경우다.
    case invalidRequest

    /// 서버에 닿지 못했다. 오프라인, 타임아웃, 취소 등이다.
    case transport(URLError)

    /// 서버가 2xx가 아닌 응답을 줬다. `response`는 서버가 보낸 에러 내용이고, JSON이 아니어서 읽지 못하면 `nil`이다.
    case server(statusCode: Int, response: ErrorResponse?)

    /// 응답은 왔지만 `Response` 모양으로 읽지 못했다.
    case decoding(DecodingError)
}
