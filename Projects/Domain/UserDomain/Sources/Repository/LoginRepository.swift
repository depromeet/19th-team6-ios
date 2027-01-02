// MARK: - LoginRepository

/// 소셜 계정으로 우리 서버에 로그인한다.
public protocol LoginRepository: Sendable {

    /// 로그인하고 회원이 다음에 할 일을 돌려준다. 성공한 뒤에 보내는 요청은 이 회원의 요청이 된다.
    /// 실패하면 에러를, 요청이 취소되면 `CancellationError`를 던진다.
    func logIn(with credential: SocialCredential) async throws -> LoginResult
}
