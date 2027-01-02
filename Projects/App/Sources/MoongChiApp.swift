import SwiftUI

import SocialAuthProvider

@main
struct MoongChiApp: App {

    /// 로그인에 필요한 의존성. 앱이 하나만 만든다.
    private let loginDependencies: LoginDependencies

    /// 첫 화면을 정하는 상태.
    @State private var rootViewModel: RootViewModel

    /// 로그인 의존성을 만들고 첫 화면 상태를 꺼낸다.
    init() {
        let loginDependencies = LoginDependencies()
        self.loginDependencies = loginDependencies
        self._rootViewModel = State(initialValue: loginDependencies.makeRootViewModel())
    }

    var body: some Scene {
        WindowGroup {
            // 카카오톡에서 로그인하고 돌아올 때 주소를 받는다.
            RootView(viewModel: self.rootViewModel)
                .onOpenURL { self.loginDependencies.kakaoAuthenticator.handleOpenURL($0) }
        }
    }
}
