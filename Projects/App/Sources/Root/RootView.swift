import SwiftUI

import LoginFeature

// MARK: - RootView

/// 로그인하지 않았으면 로그인을, 로그인했으면 탭 화면을 보인다.
struct RootView: View {

    /// 어느 화면을 보일지 정하는 상태.
    let viewModel: RootViewModel

    var body: some View {
        switch self.viewModel.route {
        case let .login(loginViewModel):
            LoginFlowView(viewModel: loginViewModel) { self.viewModel.openHome() }
        case let .home(home):
            ContentView(
                ledgerHomeViewModel: home.ledgerHomeViewModel,
                groupHomeViewModel: home.groupHomeViewModel,
                myPageViewModel: home.myPageViewModel,
                makeAddTransactionViewModel: home.makeAddTransactionViewModel,
                makeCategoryListViewModel: home.makeCategoryListViewModel,
                makeFavoriteListViewModel: home.makeFavoriteListViewModel,
                makeComposer: home.makeComposer,
                onLogOut: self.viewModel.openLogin
            )
        }
    }
}
