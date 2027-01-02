import Network
import UserDomain

// MARK: - AuthAPI

/// 소셜 계정으로 로그인하고 로그아웃하는 요청과, 토큰을 다시 발급받는 요청을 만든다.
enum AuthAPI {

    /// 로그인 방식에 맞는 API를 고른다. 로그인 전이라 토큰 없이 부르고, 응답은 방식과 관계없이 같다.
    static func logIn(with credential: SocialCredential) -> Endpoint<LoginResponse> {
        switch credential {
        case let .kakao(accessToken):
            Endpoint(
                path: "/api/v1/auth/kakao",
                method: .post,
                body: KakaoLoginRequest(accessToken: accessToken),
                requiresAuth: false
            )
        }
    }

    /// 서버에 저장된 refreshToken을 지운다. 이미 로그아웃했어도 성공한다.
    static func logOut() -> Endpoint<EmptyResponse> {
        Endpoint(path: "/api/v1/members/me/logout", method: .post)
    }

    /// 로그인할 때나 마지막으로 재발급할 때 받은 refreshToken으로 새 토큰을 받는다. accessToken이 만료된 뒤라 토큰 없이 부른다.
    static func reissue(refreshToken: String) -> Endpoint<TokenResponse> {
        Endpoint(
            path: "/api/v1/auth/reissue",
            method: .post,
            body: ReissueRequest(refreshToken: refreshToken),
            requiresAuth: false
        )
    }
}
