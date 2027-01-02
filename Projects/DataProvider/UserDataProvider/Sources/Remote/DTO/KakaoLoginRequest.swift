// MARK: - KakaoLoginRequest

/// `POST /api/v1/auth/kakao`의 바디.
struct KakaoLoginRequest: Encodable, Sendable {

    /// 카카오 로그인으로 받은 카카오의 accessToken이다.
    let accessToken: String
}
