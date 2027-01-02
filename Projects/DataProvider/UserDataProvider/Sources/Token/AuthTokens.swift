// MARK: - AuthTokens

/// 우리 서버가 로그인한 회원에게 발급한 토큰 한 쌍이다. 재발급하면 둘 다 새 값으로 바뀌므로 늘 함께 저장한다.
public struct AuthTokens: Sendable, Equatable, Codable {

    /// 요청의 `Authorization` 헤더에 붙이는 토큰이다.
    public let accessToken: String
    /// accessToken이 만료됐을 때 새 토큰을 받는 데 쓴다. 한 번 쓰면 무효가 된다.
    public let refreshToken: String
}
