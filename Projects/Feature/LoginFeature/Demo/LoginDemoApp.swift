import SwiftUI

import LoginFeature
import UserDataProvider
import UserDomain

/// 카카오로 시작하면 늘 가입이 필요한 회원으로 본다.
@main
struct LoginDemoApp: App {

    /// 로그인 화면의 상태. 가입을 마치고 시작하기를 누르면 새로 만들어 로그인으로 돌아온다.
    @State private var viewModel = Self.makeViewModel()

    /// 데모에서는 실제 로그인과 가입 요청을 보내지 않는다.
    var body: some Scene {
        WindowGroup {
            LoginFlowView(viewModel: self.viewModel) {
                self.viewModel = Self.makeViewModel()
            }
        }
    }

    /// Mock 구현으로 로그인부터 시작하는 상태를 만든다.
    private static func makeViewModel() -> LoginViewModel {
        LoginViewModel(
            logInWithKakaoUseCase: LogInUseCaseImpl(
                authenticator: MockSocialAuthenticator(),
                repository: MockLoginRepository()
            ),
            makeSignUpViewModel: {
                SignUpViewModel(
                    signUpUseCase: SignUpUseCaseImpl(
                        signUpRepository: MockSignUpRepository(),
                        loginRepository: MockLoginRepository()
                    ),
                    fetchServiceDocumentUseCase: FetchServiceDocumentUseCaseImpl(
                        repository: MockServiceDocumentRepository()
                    )
                )
            }
        )
    }
}
