import SwiftUI

import DesignSystem

extension View {

    /// 앱의 루트처럼 토스트 목록을 들고, 안쪽 화면이 띄운 토스트를 그린다.
    func demoToasts() -> some View {
        modifier(DemoToastsModifier())
    }
}

// MARK: - DemoToastsModifier

/// `demoToasts()`가 쓰는 모디파이어.
private struct DemoToastsModifier: ViewModifier {

    /// 떠 있는 토스트.
    @State private var toasts: [ToastItem] = []

    func body(content: Content) -> some View {
        content
            .toastStack(self.$toasts)
            .environment(\.showToast, ShowToastAction { [toasts = self.$toasts] item in
                toasts.wrappedValue.append(item)
            })
    }
}
