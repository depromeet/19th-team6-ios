// MARK: - SignUpRepository

/// 신규 회원의 온보딩을 마치고 서버에 저장된 가입 정보를 반환한다.
public protocol SignUpRepository: Sendable {

    /// 이미 가입된 계정이면 새로 저장하지 않고 기존 가입 정보를 돌려준다.
    /// 가입을 완료하지 못하면 `SignUpError`를, 요청이 취소되면 `CancellationError`를 던진다.
    func signUp(_ submission: SignUpSubmission) async throws -> SignUpRegistration
}
