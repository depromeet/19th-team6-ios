// MARK: - SignUpUseCase

/// 소셜 로그인에서 신규 회원으로 확인된 경우에만 사용한다.
public protocol SignUpUseCase: Sendable {

    /// 가입을 요청하고 결과를 돌려준다. 가입을 완료하지 못하면 `SignUpError`를 던진다.
    func execute(_ submission: SignUpSubmission) async throws -> SignUpResult
}

// MARK: - SignUpUseCaseImpl

/// 회원 가입을 요청하고, 마치면 로그인이 이어지도록 기록한다.
public struct SignUpUseCaseImpl: Sendable {

    /// 데모에서는 모의 저장소를 사용한다.
    private let signUpRepository: any SignUpRepository
    /// 가입을 마쳤다고 기록할 저장소다.
    private let loginRepository: any LoginRepository

    /// 가입 정보를 등록할 저장소와, 로그인할 때 쓴 저장소를 받는다.
    public init(signUpRepository: any SignUpRepository, loginRepository: any LoginRepository) {
        self.signUpRepository = signUpRepository
        self.loginRepository = loginRepository
    }
}

// MARK: - SignUpUseCase

extension SignUpUseCaseImpl: SignUpUseCase {

    /// 이미 가입된 계정이면 저장된 정보를 조회한다. 제출한 값과 같으면 앞선 요청이 처리된 것이라 가입 완료로 본다.
    public func execute(_ submission: SignUpSubmission) async throws -> SignUpResult {
        do {
            let registration = try await self.signUpRepository.signUp(submission)
            self.loginRepository.completeSignUp()
            return .completed(registration)
        } catch SignUpError.alreadyRegistered {
            let registration = try await self.signUpRepository.fetchRegistration()
            self.loginRepository.completeSignUp()
            return registration.matches(submission) ? .completed(registration) : .alreadyRegistered(registration)
        }
    }
}
