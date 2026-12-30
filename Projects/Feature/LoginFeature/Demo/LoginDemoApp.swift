import SwiftUI

import DesignSystem
import LoginFeature

/// 로그인 화면을 반복해서 확인하는 데모다.
@main
struct LoginDemoApp: App {

    /// 비회원 진입 여부다.
    @State private var isGuest = false

    /// 비회원으로 진입하면 처음부터 다시 볼 수 있다.
    var body: some Scene {
        WindowGroup {
            if self.isGuest {
                Button("스플래시 다시 보기") { self.isGuest = false }
                    .buttonStyle(.dsPlain)
            } else {
                LoginView { self.isGuest = true }
            }
        }
    }
}
