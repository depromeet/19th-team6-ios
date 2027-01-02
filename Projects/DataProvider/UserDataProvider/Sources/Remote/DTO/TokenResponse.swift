// MARK: - TokenResponse

/// 토큰 재발급 API의 `data`.
struct TokenResponse: Decodable, Sendable {

    /// 새로 발급된 accessToken이다.
    let accessToken: String
    /// 새로 발급된 refreshToken이다. 재발급에 쓴 refreshToken은 무효가 된다.
    let refreshToken: String

    /// 저장할 토큰 한 쌍이다.
    var tokens: AuthTokens {
        AuthTokens(accessToken: self.accessToken, refreshToken: self.refreshToken)
    }
}
