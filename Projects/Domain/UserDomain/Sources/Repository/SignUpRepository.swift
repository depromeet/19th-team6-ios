// MARK: - SignUpRepository

/// 신규 회원의 가입 정보를 저장하고 조회한다.
public protocol SignUpRepository: Sendable {

    /// 가입 정보를 저장하고 서버에 저장된 값을 돌려준다. 이미 가입된 계정이면 `SignUpError.alreadyRegistered`를 던진다.
    /// 그 밖에 가입을 완료하지 못하면 `SignUpError`를, 요청이 취소되면 `CancellationError`를 던진다.
    func signUp(_ submission: SignUpSubmission) async throws -> SignUpRegistration

    /// 이미 가입된 계정에 저장된 정보를 조회한다. 실패하면 `signUp(_:)`과 같은 에러를 던진다.
    func fetchRegistration() async throws -> SignUpRegistration
}
