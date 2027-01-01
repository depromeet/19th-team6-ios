import UserDomain

// MARK: - MockSignUpRepository

/// 데모에서 입력한 이름으로 가입 완료 화면을 확인한다. 서버에는 저장하지 않는다.
public struct MockSignUpRepository: Sendable {

    /// 가입 시도마다 전달된 값만 사용한다.
    public init() {}
}

// MARK: - SignUpRepository

extension MockSignUpRepository: SignUpRepository {

    /// 제출한 값이 그대로 저장된 것으로 본다.
    public func signUp(_ submission: SignUpSubmission) async throws -> SignUpRegistration {
        SignUpRegistration(name: submission.name, agreesToMarketing: submission.consents.contains(.marketing))
    }
}
