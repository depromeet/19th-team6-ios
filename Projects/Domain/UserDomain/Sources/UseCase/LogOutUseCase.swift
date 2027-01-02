// MARK: - LogOutUseCase

/// 이 기기에서 로그아웃한다.
public protocol LogOutUseCase: Sendable {

    /// 끝나면 다시 로그인하기 전까지 회원의 데이터를 요청할 수 없다. 서버에 닿지 못해도 로그아웃된다.
    func execute() async
}

// MARK: - LogOutUseCaseImpl

/// 로그인 저장소에 로그아웃을 요청한다.
public struct LogOutUseCaseImpl: Sendable {

    /// 로그인을 관리하는 저장소다.
    private let repository: any LoginRepository

    /// 로그인할 때와 같은 저장소를 받는다.
    public init(repository: any LoginRepository) {
        self.repository = repository
    }
}

// MARK: - LogOutUseCase

extension LogOutUseCaseImpl: LogOutUseCase {

    /// 저장소에 그대로 맡긴다.
    public func execute() async {
        await self.repository.logOut()
    }
}
