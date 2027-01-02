// MARK: - AuthTokenStore

/// 로그인한 회원의 토큰을 보관하는 곳이다. 토큰은 서버와 통신하는 데만 쓰여서 Domain에 두지 않는다.
public protocol AuthTokenStore: Sendable {

    /// 저장된 토큰을 읽는다. 로그인하지 않았으면 `nil`이다.
    func load() throws -> AuthTokens?

    /// 토큰을 저장한다. 이미 저장된 토큰이 있으면 바꾼다.
    func save(_ tokens: AuthTokens) throws

    /// 저장된 토큰을 지운다. 저장된 토큰이 없어도 실패하지 않는다.
    func delete() throws
}
