import UserDomain

// MARK: - MockSocialAuthenticator

/// 데모에서 소셜 로그인 화면을 띄우지 않고 바로 인증에 성공한다.
public struct MockSocialAuthenticator: Sendable {

    /// 소셜 계정 없이 시작한다.
    public init() {}
}

// MARK: - SocialAuthenticator

extension MockSocialAuthenticator: SocialAuthenticator {

    /// `MockLoginRepository`가 확인하지 않는 가짜 값을 돌려준다.
    public func authenticate() async throws -> SocialCredential {
        .kakao(accessToken: "mock")
    }
}
