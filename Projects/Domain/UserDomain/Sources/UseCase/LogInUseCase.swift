// MARK: - LogInUseCase

/// 소셜 계정으로 로그인한다. 어떤 계정으로 할지는 앱이 구현을 만들 때 정한다.
public protocol LogInUseCase: Sendable {

    /// 로그인하고 회원이 다음에 할 일을 돌려준다.
    /// 사용자가 그만두면 `CancellationError`를, 그 밖에 로그인하지 못하면 에러를 던진다.
    func execute() async throws -> LoginResult
}

// MARK: - LogInUseCaseImpl

/// 소셜 인증과 우리 서버 로그인을 차례로 잇는다. 로그인 방식이 달라도 같은 순서를 쓴다.
public struct LogInUseCaseImpl: Sendable {

    /// 소셜 계정을 확인한다. 카카오와 애플이 다른 부분은 여기뿐이다.
    private let authenticator: any SocialAuthenticator
    /// 확인한 계정으로 우리 서버에 로그인한다.
    private let repository: any LoginRepository

    /// 로그인 방식에 맞는 인증 구현과 로그인할 저장소를 받는다.
    public init(authenticator: any SocialAuthenticator, repository: any LoginRepository) {
        self.authenticator = authenticator
        self.repository = repository
    }
}

// MARK: - LogInUseCase

extension LogInUseCaseImpl: LogInUseCase {

    /// 소셜 인증을 마친 뒤에만 서버에 요청한다.
    public func execute() async throws -> LoginResult {
        let credential = try await self.authenticator.authenticate()
        return try await self.repository.logIn(with: credential)
    }
}
