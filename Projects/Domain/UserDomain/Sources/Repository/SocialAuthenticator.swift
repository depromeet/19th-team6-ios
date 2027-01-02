// MARK: - SocialAuthenticator

/// 소셜 계정의 주인인지 확인한다. 로그인 방식마다 구현이 하나씩 있다.
public protocol SocialAuthenticator: Sendable {

    /// 소셜 로그인 화면을 띄우고, 사용자가 마치면 증명하는 값을 돌려준다.
    /// 사용자가 그만두거나 부른 작업이 취소되면 `CancellationError`를, 그 밖에 인증하지 못하면 에러를 던진다.
    func authenticate() async throws -> SocialCredential
}
