// MARK: - AccessTokenProvider

/// `APIClient`가 요청에 붙일 서버 accessToken을 주는 곳. `APIClient`는 여기서 accessToken을 받아 쓰기만 한다.
/// 토큰 저장, refreshToken으로 재발급하기 같은 관리는 이 프로토콜을 채택한 구현이 안에서 맡는다.
///
/// ```swift
/// struct FixedAccessTokenProvider: AccessTokenProvider {
///     let token: String
///     func accessToken() async -> String? { self.token }
/// }
/// ```
public protocol AccessTokenProvider: Sendable {

    /// 지금 쓸 accessToken. 로그인 전이라 토큰이 없으면 `nil`이다.
    func accessToken() async -> String?
}
