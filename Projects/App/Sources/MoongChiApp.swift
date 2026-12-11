import SwiftUI

@main
struct MoongChiApp: App {

    init() {
        // 스크롤 안의 버튼도 누르는 즉시 눌림 상태가 되게 합니다. 기본값이면 약 170ms 늦게 흐려집니다.
        UIScrollView.appearance().delaysContentTouches = false
        LocalNotifications.shared.install()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
