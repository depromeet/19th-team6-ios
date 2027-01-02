import Network
import UserDomain

// MARK: - AuthAPI

/// 소셜 계정으로 로그인하는 요청을 만든다.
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
}
