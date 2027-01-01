import SwiftUI

import DesignSystem
import MyPageFeature

/// 마이페이지 기능만 실행하는 데모 앱.
@main
struct MyPageFeatureDemoApp: App {

    /// 데모 전체 토스트 목록.
    @State private var toasts: [ToastItem] = []

    var body: some Scene {
        WindowGroup {
            MyPageView()
                .toastStack(self.$toasts)
                .environment(\.showToast, ShowToastAction { [toasts = self.$toasts] message in
                    toasts.wrappedValue.append(ToastItem(message: message))
                })
        }
    }
}
