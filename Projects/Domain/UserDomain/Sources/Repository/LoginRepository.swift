import Combine

// MARK: - LoginRepository

/// 소셜 계정으로 우리 서버에 로그인하고, 그 로그인이 이어지는 동안을 관리한다.
public protocol LoginRepository: Sendable {

    /// 가입까지 마친 회원의 로그인이 기기에 남아 있는지 나타낸다. 서버에 묻지 않아서 앱을 켜자마자 읽을 수 있다.
    /// 로그인만 하고 가입을 마치지 않았으면 `false`다.
    var hasSavedLogin: Bool { get }

    /// 로그인이 만료돼 다시 로그인해야 할 때마다 내보낸다.
    var loginExpirationPublisher: AnyPublisher<Void, Never> { get }

    /// 로그인하고 회원이 다음에 할 일을 돌려준다. 성공한 뒤에 보내는 요청은 이 회원의 요청이 된다.
    /// 실패하면 에러를, 요청이 취소되면 `CancellationError`를 던진다.
    func logIn(with credential: SocialCredential) async throws -> LoginResult

    /// 로그인한 회원이 가입까지 마쳤다고 기록한다. 이때부터 `hasSavedLogin`이 `true`가 된다.
    func completeSignUp()

    /// 기기에 남은 로그인을 지우고 서버에도 알린다. 서버에 알리지 못해도 기기에서는 로그아웃된다.
    func logOut() async
}
