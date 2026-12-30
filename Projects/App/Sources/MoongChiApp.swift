import SwiftUI

import GroupHomeFeature
import LedgerFeature
import LoginFeature

@main
struct MoongChiApp: App {

    /// 비회원으로 시작한 사용자는 다음 실행부터 홈으로 바로 이동한다.
    @AppStorage("hasChosenGuestMode") private var hasChosenGuestMode = false

    /// 가계부 홈 상태.
    @State private var ledgerHomeViewModel: LedgerHomeViewModel

    /// 그룹 홈 상태.
    @State private var groupHomeViewModel: GroupHomeViewModel

    /// 기록할 날짜를 받아 내역추가 화면의 상태를 만든다.
    private let makeAddTransactionViewModel: (Date) -> AddTransactionViewModel

    /// 의존성을 등록하고 첫 화면 상태를 꺼낸다.
    init() {
        let container = DIContainer()
        container.registerAppDependencies()

        self._ledgerHomeViewModel = State(initialValue: container.resolve(LedgerHomeViewModel.self))
        self._groupHomeViewModel = State(initialValue: container.resolve(GroupHomeViewModel.self))
        self.makeAddTransactionViewModel = { container.makeAddTransactionViewModel(recordDate: $0) }
    }

    var body: some Scene {
        WindowGroup {
            if self.hasChosenGuestMode {
                ContentView(
                    ledgerHomeViewModel: self.ledgerHomeViewModel,
                    groupHomeViewModel: self.groupHomeViewModel,
                    makeAddTransactionViewModel: self.makeAddTransactionViewModel
                )
            } else {
                LoginView { self.hasChosenGuestMode = true }
            }
        }
    }
}
