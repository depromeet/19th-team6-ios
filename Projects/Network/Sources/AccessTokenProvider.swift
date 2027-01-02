// MARK: - AccessTokenProvider

/// `APIClient`가 요청에 붙일 서버 accessToken을 주는 곳. `APIClient`는 여기서 accessToken을 받아 쓰기만 한다.
/// 토큰 저장, refreshToken으로 재발급하기 같은 관리는 이 프로토콜을 채택한 구현이 안에서 맡는다.
///
/// ```swift
/// struct FixedAccessTokenProvider: AccessTokenProvider {
///     let token: String
///     func accessToken() async -> String? { self.token }
///     func renewedAccessToken(replacing rejectedToken: String) async throws(NetworkError) -> String? { nil }
/// }
/// ```
public protocol AccessTokenProvider: Sendable {

    /// 지금 쓸 accessToken. 로그인 전이라 토큰이 없으면 `nil`이다.
    func accessToken() async -> String?

    /// 서버가 `rejectedToken`을 401로 거절했을 때 대신 쓸 새 accessToken. 다시 로그인해야 하면 `nil`이다.
    /// 여러 요청이 같은 토큰으로 동시에 거절되면 요청마다 불린다.
    /// 통신에 실패해 새 토큰을 받지 못했으면 에러를 던진다. 로그인은 그대로라 나중에 다시 시도할 수 있다.
    func renewedAccessToken(replacing rejectedToken: String) async throws(NetworkError) -> String?
}
