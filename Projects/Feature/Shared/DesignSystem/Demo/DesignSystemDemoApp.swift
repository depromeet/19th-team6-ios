import SwiftUI

import DesignSystem

/// 디자인 시스템의 Foundation과 Components를 한곳에서 띄워 보는 데모 앱(Storybook 역할).
@main
struct DesignSystemDemoApp: App {

    var body: some Scene {
        WindowGroup {
            CatalogView()
        }
    }
}
