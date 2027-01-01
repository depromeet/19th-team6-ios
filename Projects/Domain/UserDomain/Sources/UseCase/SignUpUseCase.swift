// MARK: - SignUpUseCase

/// 소셜 로그인에서 신규 회원으로 확인된 경우에만 사용한다.
public protocol SignUpUseCase: Sendable {

    /// 가입을 요청하고 결과를 돌려준다. 가입을 완료하지 못하면 `SignUpError`를 던진다.
    func execute(_ submission: SignUpSubmission) async throws -> SignUpResult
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

    /// 이미 가입된 계정이면 저장된 정보를 조회한다. 제출한 값과 같으면 앞선 요청이 처리된 것이라 가입 완료로 본다.
    public func execute(_ submission: SignUpSubmission) async throws -> SignUpResult {
        do {
            return try await .completed(self.repository.signUp(submission))
        } catch SignUpError.alreadyRegistered {
            let registration = try await self.repository.fetchRegistration()
            return registration.matches(submission) ? .completed(registration) : .alreadyRegistered(registration)
        }
    }
}
