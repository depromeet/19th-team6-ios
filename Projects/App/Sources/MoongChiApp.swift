import SwiftUI

import GroupHomeFeature
import LedgerFeature

@main
struct MoongChiApp: App {

    /// 가계부 홈 상태.
    @State private var ledgerHomeViewModel: LedgerHomeViewModel

    /// 그룹 홈 상태.
    @State private var groupHomeViewModel: GroupHomeViewModel

    /// 의존성을 등록하고 첫 화면 상태를 꺼낸다.
    init() {
        let container = DIContainer()
        container.registerAppDependencies()

        self._ledgerHomeViewModel = State(initialValue: container.resolve(LedgerHomeViewModel.self))
        self._groupHomeViewModel = State(initialValue: container.resolve(GroupHomeViewModel.self))
    }

    var body: some Scene {
        WindowGroup {
            ContentView(
                ledgerHomeViewModel: self.ledgerHomeViewModel,
                groupHomeViewModel: self.groupHomeViewModel
            )
        }
    }
}
