import SwiftUI

import GroupHomeFeature
import LedgerFeature
import MyPageFeature
import ShouldIBuyCreateFeature

@main
struct MoongChiApp: App {

    /// 작성할 때마다 빈 화면 상태를 만든다.
    private let makeComposer: (Bool) -> ShouldIBuyViewModel

    /// 가계부 홈 상태.
    @State private var ledgerHomeViewModel: LedgerHomeViewModel

    /// 그룹 홈 상태.
    @State private var groupHomeViewModel: GroupHomeViewModel

    /// 기록할 날짜를 받아 내역추가 화면의 상태를 만든다.
    private let makeAddTransactionViewModel: (Date) -> AddTransactionViewModel

    /// 내 카테고리 화면의 상태를 만든다.
    private let makeCategoryListViewModel: () -> CategoryListViewModel

    /// 내 즐겨찾기 화면의 상태를 만든다.
    private let makeFavoriteListViewModel: () -> FavoriteListViewModel

    /// 의존성을 등록하고 첫 화면 상태를 꺼낸다.
    init() {
        let container = DIContainer()
        container.registerAppDependencies()
        self.makeComposer = container.makeComposer(comparison:)

        self._ledgerHomeViewModel = State(initialValue: container.resolve(LedgerHomeViewModel.self))
        self._groupHomeViewModel = State(initialValue: container.resolve(GroupHomeViewModel.self))
        self.makeAddTransactionViewModel = { container.makeAddTransactionViewModel(recordDate: $0) }
        self.makeCategoryListViewModel = container.makeCategoryListViewModel
        self.makeFavoriteListViewModel = container.makeFavoriteListViewModel
    }

    var body: some Scene {
        WindowGroup {
            ContentView(
                ledgerHomeViewModel: self.ledgerHomeViewModel,
                groupHomeViewModel: self.groupHomeViewModel,
                makeAddTransactionViewModel: self.makeAddTransactionViewModel,
                makeCategoryListViewModel: self.makeCategoryListViewModel,
                makeFavoriteListViewModel: self.makeFavoriteListViewModel,
                makeComposer: self.makeComposer
            )
        }
    }
}
