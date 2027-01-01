import SwiftUI

import LoginFeature

/// 스플래시와 로그인 화면을 확인하는 데모다.
@main
struct LoginDemoApp: App {

    /// 앱을 시작하면 로그인 화면을 표시한다.
    var body: some Scene {
        WindowGroup {
            LoginView()
        }
    }
}
