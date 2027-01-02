import Testing

@testable import LoginFeature
import UserDomain

// MARK: - LoginViewModelTests

/// 로그인 결과에 따라 화면이 다음에 할 일을 검증한다.
@MainActor
struct LoginViewModelTests {

    /// 가입을 마친 회원은 가입 화면 없이 바로 마친다.
    @Test func signedUp() async {
        let viewModel = self.makeViewModel { .signedUp }

        #expect(await viewModel.logIn(with: .kakao))
        #expect(viewModel.signUpViewModel == nil)
        #expect(viewModel.notice == nil)
    }

    /// 가입이 필요하면 로그인을 마치지 않고 가입을 시작한다.
    @Test func signUpRequired() async {
        let viewModel = self.makeViewModel { .signUpRequired }

        #expect(await !viewModel.logIn(with: .kakao))
        #expect(viewModel.signUpViewModel != nil)
    }

    /// 사용자가 그만둔 것은 알리지 않고, 실패만 알린다.
    @Test func cancellationIsNotFailure() async {
        let cancelled = self.makeViewModel { throw CancellationError() }
        #expect(await !cancelled.logIn(with: .kakao))
        #expect(cancelled.notice == nil)

        let failed = self.makeViewModel { throw LoginFailure() }
        #expect(await !failed.logIn(with: .kakao))
        #expect(failed.notice == "로그인하지 못했어요")
    }

    /// 카카오톡에서 답 없이 돌아온 뒤 다시 누르면, 앞의 로그인을 취소하고 새로 시작한 결과만 쓴다.
    @Test func retryCancelsPreviousLogIn() async {
        let useCase = NeverReplyingOnceUseCase()
        let viewModel = self.makeViewModel(useCase: useCase)

        let first = Task { await viewModel.logIn(with: .kakao) }
        await useCase.waitUntilStarted()
        let second = await viewModel.logIn(with: .kakao)

        #expect(second)
        #expect(await !first.value)
        #expect(viewModel.notice == nil)
    }

    /// 정해 둔 결과로 끝나는 로그인으로 상태를 만든다.
    private func makeViewModel(
        result: @escaping @Sendable () async throws -> LoginResult
    ) -> LoginViewModel {
        self.makeViewModel(useCase: StubLogInUseCase(result: result))
    }

    /// 가입은 시작하는 것만 확인하고 요청은 보내지 않는다.
    private func makeViewModel(useCase: any LogInUseCase) -> LoginViewModel {
        LoginViewModel(logInWithKakaoUseCase: useCase) {
            SignUpViewModel(
                signUpUseCase: UnusedSignUpUseCase(),
                fetchServiceDocumentUseCase: UnusedFetchServiceDocumentUseCase()
            )
        }
    }
}

// MARK: - StubLogInUseCase

/// 정해 둔 결과를 돌려준다.
private struct StubLogInUseCase: LogInUseCase {

    let result: @Sendable () async throws -> LoginResult

    func execute() async throws -> LoginResult {
        try await self.result()
    }
}

// MARK: - NeverReplyingOnceUseCase

/// 처음 부르면 취소될 때까지 끝나지 않고, 다음부터는 바로 성공한다.
private actor NeverReplyingOnceUseCase: LogInUseCase {

    private var hasStarted = false
    private var startWaiter: CheckedContinuation<Void, Never>?

    func execute() async throws -> LoginResult {
        guard !self.hasStarted else {
            return .signedUp
        }

        self.hasStarted = true
        self.startWaiter?.resume()
        self.startWaiter = nil
        try await Task.sleep(for: .seconds(60))
        return .signUpRequired
    }

    /// 첫 로그인이 시작될 때까지 기다린다.
    func waitUntilStarted() async {
        guard !self.hasStarted else {
            return
        }

        await withCheckedContinuation { self.startWaiter = $0 }
    }
}

// MARK: - LoginFailure

/// 서버 실패를 대신한다.
private struct LoginFailure: Error {}

// MARK: - UnusedSignUpUseCase

/// 가입 상태를 만드는 데만 쓴다.
private struct UnusedSignUpUseCase: SignUpUseCase {

    func execute(_ submission: SignUpSubmission) async throws -> SignUpResult {
        throw SignUpError.unavailable
    }
}

// MARK: - UnusedFetchServiceDocumentUseCase

/// 가입 상태를 만드는 데만 쓴다.
private struct UnusedFetchServiceDocumentUseCase: FetchServiceDocumentUseCase {

    func execute(_ kind: ServiceDocument.Kind) async throws -> ServiceDocument {
        throw SignUpError.unavailable
    }
}
