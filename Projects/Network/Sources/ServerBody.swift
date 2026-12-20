import Foundation

// MARK: - SuccessBody

/// 서버가 모든 성공 응답을 감싸 보내는 `{"data": ...}`. `APIClient`가 `data` 값만 꺼내 돌려준다.
struct SuccessBody<Payload: Decodable>: Decodable {

    /// 실제 응답 값. 예: 카테고리 목록 API면 `{ expense, income }`.
    let data: Payload
}

// MARK: - ErrorBody

/// 서버가 실패할 때 보내는 `{"code": "A004", "message": "인증이 필요합니다."}`. `NetworkError.server`에 담겨 나간다.
/// swagger의 `ErrorResponse` 스키마다.
///
/// ```swift
/// catch NetworkError.server(_, let body) where body?.code == "A004" {
///     // 인증이 필요하다
/// }
/// ```
public struct ErrorBody: Decodable, Sendable {

    /// 서버가 정한 에러 코드. 예: `A004`(인증 필요), `C001`(입력값 오류).
    public let code: String?

    /// 서버가 준 에러 설명.
    public let message: String?
}
