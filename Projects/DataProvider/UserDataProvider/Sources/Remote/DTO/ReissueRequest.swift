// MARK: - ReissueRequest

/// `POST /api/v1/auth/reissue`의 바디.
struct ReissueRequest: Encodable, Sendable {

    /// 로그인하거나 재발급할 때 마지막으로 받은 refreshToken이다.
    let refreshToken: String
}
