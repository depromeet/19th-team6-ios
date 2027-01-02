import Foundation
import Testing

@testable import UserDataProvider
import UserDomain

/// 로그인 서버와 주고받는 필드 이름과 값 변환을 검증한다.
struct AuthAPITests {

    /// 카카오 토큰은 본문에 담고, 로그인 전이라 우리 서버의 토큰은 붙이지 않는다.
    @Test func kakaoLoginRequest() throws {
        let endpoint = AuthAPI.logIn(with: .kakao(accessToken: "kakao-token"))
        let payload = try #require(endpoint.body)
        let data = try JSONEncoder().encode(payload)
        let body = try JSONDecoder().decode([String: String].self, from: data)
        #expect(endpoint.path == "/api/v1/auth/kakao")
        #expect(!endpoint.requiresAuth)
        #expect(body == ["accessToken": "kakao-token"])
    }

    /// 가입을 끝내지 않은 회원만 가입 화면으로 보낸다.
    @Test(arguments: [(true, LoginResult.signUpRequired), (false, LoginResult.signedUp)])
    func loginResult(isNewMember: Bool, expected: LoginResult) throws {
        let data = Data(#"{"accessToken":"access","refreshToken":"refresh","isNewMember":\#(isNewMember)}"#.utf8)
        let response = try JSONDecoder().decode(LoginResponse.self, from: data)
        #expect(response.toDomain() == expected)
        #expect(response.tokens == AuthTokens(accessToken: "access", refreshToken: "refresh"))
    }
}
