// MARK: - CheckSavedLoginUseCase

/// 앱을 켰을 때 로그인을 건너뛸 수 있는지 확인한다.
public protocol CheckSavedLoginUseCase: Sendable {

    /// 가입까지 마친 회원의 로그인이 남아 있으면 `true`다.
    func execute() -> Bool
}

// MARK: - CheckSavedLoginUseCaseImpl

/// 기기에 남은 로그인을 확인하는 구현이다.
public struct CheckSavedLoginUseCaseImpl: Sendable {

    /// 로그인을 관리하는 저장소다.
    private let repository: any LoginRepository

    /// 로그인을 확인할 저장소를 받는다.
    public init(repository: any LoginRepository) {
        self.repository = repository
    }
}

// MARK: - CheckSavedLoginUseCase

extension CheckSavedLoginUseCaseImpl: CheckSavedLoginUseCase {

    /// 서버에 묻지 않는다. 로그인이 만료됐는지는 첫 요청을 보낼 때 드러난다.
    public func execute() -> Bool {
        self.repository.hasSavedLogin
    }
}
