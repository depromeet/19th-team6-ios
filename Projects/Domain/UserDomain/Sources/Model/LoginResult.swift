// MARK: - LoginResult

/// 로그인에 성공한 회원이 다음에 할 일이다.
public enum LoginResult: Sendable, Equatable {

    /// 가입을 마친 회원이라 바로 앱을 쓸 수 있다.
    case signedUp
    /// 약관 동의와 이름 입력을 마쳐야 한다. 처음 온 회원과, 가입하다 그만두고 다시 로그인한 회원이 여기에 해당한다.
    case signUpRequired
}
