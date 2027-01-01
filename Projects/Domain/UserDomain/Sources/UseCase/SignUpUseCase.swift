// MARK: - SignUpUseCase

/// 소셜 로그인에서 신규 회원으로 확인된 경우에만 사용한다.
public protocol SignUpUseCase: Sendable {

    /// 서버에 저장된 가입 정보를 돌려준다. 제출한 값과 다르면 이미 가입된 계정이다.
    func execute(_ submission: SignUpSubmission) async throws -> SignUpRegistration
}

// MARK: - SignUpUseCaseImpl

/// 앱이 선택한 저장소에 회원 가입을 요청한다.
public struct SignUpUseCaseImpl: Sendable {

    /// 데모에서는 모의 저장소를 사용한다.
    private let repository: any SignUpRepository

    /// 가입 정보를 등록할 저장소를 받는다.
    public init(repository: any SignUpRepository) {
        self.repository = repository
    }
}

// MARK: - SignUpUseCase

extension SignUpUseCaseImpl: SignUpUseCase {

    /// 서버에 저장된 가입 정보를 그대로 전달한다.
    public func execute(_ submission: SignUpSubmission) async throws -> SignUpRegistration {
        try await self.repository.signUp(submission)
    }
}
