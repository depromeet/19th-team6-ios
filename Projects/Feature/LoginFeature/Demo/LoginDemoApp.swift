import SwiftUI

import LoginFeature
import UserDataProvider
import UserDomain

/// 두 로그인 방식 모두 인증된 신규 회원으로 가입을 시작한다.
@main
struct LoginDemoApp: App {

    /// 데모에서는 실제 가입 요청을 보내지 않는다.
    private let repository = MockSignUpRepository()
    /// 진행 중인 가입. 시작하기를 누르면 비워서 로그인으로 돌아온다.
    @State private var signUpViewModel: SignUpViewModel?

    /// 로그인 방식을 누를 때마다 새 입력 상태로 가입을 시작한다.
    var body: some Scene {
        WindowGroup {
            LoginFlowView(signUpViewModel: self.signUpViewModel) { _ in
                self.signUpViewModel = SignUpViewModel(
                    signUpUseCase: SignUpUseCaseImpl(repository: self.repository),
                    fetchServiceDocumentUseCase: FetchServiceDocumentUseCaseImpl(
                        repository: MockServiceDocumentRepository()
                    )
                )
            } onComplete: {
                self.signUpViewModel = nil
            }
        }
    }
}
