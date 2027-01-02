import Observation

import UserDomain

// MARK: - LoginNotice

/// 로그인하지 못했을 때 토스트로 알릴 내용.
enum LoginNotice {

    /// 로그인에 실패했다.
    case failed

    /// 아직 만들지 않은 로그인 방식을 골랐다.
    case notReady

    /// 토스트에 보일 문구.
    var message: String {
        switch self {
        case .failed: "로그인하지 못했어요"
        case .notReady: "준비 중인 기능이에요"
        }
    }
}

// MARK: - LoginViewModel

/// 로그인 화면의 상태다. 로그인 방식을 고른 뒤부터, 바로 앱을 쓸지 가입을 시작할지 정해질 때까지를 맡는다.
///
/// ```swift
/// LoginViewModel(logInWithKakaoUseCase: kakaoUseCase, makeSignUpViewModel: makeSignUpViewModel)
/// ```
@MainActor
@Observable
public final class LoginViewModel {

    /// 진행 중인 가입의 상태. 가입이 필요한 회원으로 확인되기 전이면 `nil`이다.
    private(set) var signUpViewModel: SignUpViewModel?
    /// 로그인하지 못했을 때 토스트로 알릴 내용. 다시 로그인을 시도하면 `nil`이 된다.
    private(set) var notice: LoginNotice?

    /// 카카오 계정으로 로그인한다.
    @ObservationIgnored private let logInWithKakaoUseCase: any LogInUseCase
    /// 가입할 때마다 빈 입력 상태를 만든다.
    @ObservationIgnored private let makeSignUpViewModel: () -> SignUpViewModel
    /// 마지막으로 시작한 로그인. 진행 중이 아니면 `nil`이다.
    @ObservationIgnored private var ongoingLogIn: Task<LoginResult, any Error>?

    /// 로그인 방식별 유스케이스와 가입 상태를 만드는 방법을 받는다.
    public init(
        logInWithKakaoUseCase: any LogInUseCase,
        makeSignUpViewModel: @escaping () -> SignUpViewModel
    ) {
        self.logInWithKakaoUseCase = logInWithKakaoUseCase
        self.makeSignUpViewModel = makeSignUpViewModel
    }
}

// MARK: - 로그인

extension LoginViewModel {

    /// 고른 방식으로 로그인한다. 바로 앱을 쓸 수 있으면 `true`를 돌려준다.
    /// 가입이 필요하면 `signUpViewModel`을 새로 만들고, 로그인하지 못하면 `notice`에 이유를 담는다.
    func logIn(with provider: LoginProvider) async -> Bool {
        self.notice = nil

        switch provider {
        case .kakao:
            return await self.logIn(using: self.logInWithKakaoUseCase)
        case .apple:
            // TODO: #98에서 애플 로그인을 붙이면 유스케이스를 부른다.
            self.notice = .notReady
            return false
        }
    }

    /// 앞서 시작한 로그인은 취소한다. 카카오톡에서 로그인하지 않고 돌아오면 끝났다는 답이 오지 않아, 다시 누르면 새로 시작해야 한다.
    private func logIn(using useCase: any LogInUseCase) async -> Bool {
        self.ongoingLogIn?.cancel()
        let logIn = Task { try await useCase.execute() }
        self.ongoingLogIn = logIn

        let result = await logIn.result
        // 기다리는 동안 다시 눌렀으면 결과는 나중에 시작한 쪽이 처리한다.
        guard self.ongoingLogIn == logIn else {
            return false
        }

        self.ongoingLogIn = nil
        switch result {
        case .success(.signedUp):
            return true
        case .success(.signUpRequired):
            self.signUpViewModel = self.makeSignUpViewModel()
            return false
        case .failure(is CancellationError):
            return false
        case .failure:
            self.notice = .failed
            return false
        }
    }
}
