import SwiftUI

import LoginFeature
import UserDataProvider
import UserDomain

/// 두 로그인 방식 모두 인증된 신규 회원으로 가입을 시작한다.
@main
struct LoginDemoApp: App {

    /// 데모에서는 실제 가입 요청을 보내지 않는다.
    private let repository = MockSignUpRepository()
    /// 가입을 취소하거나 시작하기를 누르면 로그인으로 돌아온다.
    @State private var signingUp = false

    /// 가입 화면을 열 때마다 새 입력 상태를 만든다.
    var body: some Scene {
        WindowGroup {
            LoginView { _ in self.signingUp = true }
                .fullScreenCover(isPresented: self.$signingUp) {
                    SignUpView(viewModel: SignUpViewModel(
                        signUpUseCase: SignUpUseCaseImpl(repository: self.repository),
                        fetchServiceDocumentUseCase: FetchServiceDocumentUseCaseImpl(
                            repository: MockServiceDocumentRepository()
                        )
                    )) {
                        self.signingUp = false
                    }
                }
        }
    }
}
