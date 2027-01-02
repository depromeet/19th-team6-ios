import Foundation

import GroupHomeFeature
import LedgerFeature
import MoongChiNetwork
import MyPageFeature
import ShouldIBuyCreateFeature
import UserDomain

// MARK: - HomeDependencies

/// 로그인한 회원이 쓰는 탭 화면의 상태다. 다른 회원으로 로그인하면 새로 만든다.
struct HomeDependencies {

    /// 가계부 홈 상태.
    let ledgerHomeViewModel: LedgerHomeViewModel

    /// 그룹 홈 상태.
    let groupHomeViewModel: GroupHomeViewModel

    /// 마이 홈 상태.
    let myPageViewModel: MyPageViewModel

    /// 기록할 날짜를 받아 내역추가 화면의 상태를 만든다.
    let makeAddTransactionViewModel: (Date) -> AddTransactionViewModel

    /// 내 카테고리 화면의 상태를 만든다.
    let makeCategoryListViewModel: () -> CategoryListViewModel

    /// 내 즐겨찾기 화면의 상태를 만든다.
    let makeFavoriteListViewModel: () -> FavoriteListViewModel

    /// 작성할 때마다 빈 화면 상태를 만든다.
    let makeComposer: (Bool) -> ShouldIBuyViewModel

    /// 로그인한 회원의 통로와 로그인을 관리하는 저장소로 의존성을 등록하고 첫 화면 상태를 꺼낸다.
    init(client: APIClient, loginRepository: any LoginRepository) {
        let container = DIContainer()
        container.registerAppDependencies(client: client, loginRepository: loginRepository)

        self.ledgerHomeViewModel = container.resolve(LedgerHomeViewModel.self)
        self.groupHomeViewModel = container.resolve(GroupHomeViewModel.self)
        self.myPageViewModel = container.resolve(MyPageViewModel.self)
        self.makeAddTransactionViewModel = { container.makeAddTransactionViewModel(recordDate: $0) }
        self.makeCategoryListViewModel = container.makeCategoryListViewModel
        self.makeFavoriteListViewModel = container.makeFavoriteListViewModel
        self.makeComposer = container.makeComposer(comparison:)
    }
}
