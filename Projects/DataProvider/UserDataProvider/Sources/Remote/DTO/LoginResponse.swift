import UserDomain

// MARK: - LoginResponse

/// 소셜 로그인 API의 `data`.
struct LoginResponse: Decodable, Sendable {

    /// 우리 서버의 accessToken이다.
    let accessToken: String
    /// 우리 서버의 refreshToken이다.
    let refreshToken: String
    /// 약관 동의와 이름 입력을 아직 끝내지 않았는지 나타낸다. 처음 온 회원이 아니어도 가입하다 그만뒀으면 true다.
    let isNewMember: Bool

    /// 저장할 토큰 한 쌍이다.
    var tokens: AuthTokens {
        AuthTokens(accessToken: self.accessToken, refreshToken: self.refreshToken)
    }

    /// 가입을 마쳤는지에 따라 회원이 다음에 할 일로 바꾼다.
    func toDomain() -> LoginResult {
        self.isNewMember ? .signUpRequired : .signedUp
    }
}
