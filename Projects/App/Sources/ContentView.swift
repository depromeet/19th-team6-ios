import SwiftUI

import BudgetDataProvider
import BudgetDomain
import DesignSystem
import GroupDataProvider
import GroupDomain
import GroupHomeFeature
import LedgerFeature
import ShouldIBuyDataProvider
import ShouldIBuyDomain
import ShouldIBuyFeature
import TransactionDataProvider
import TransactionDomain

// MARK: - ContentView

/// 앱의 루트 화면. 탭을 나누고, 기능 화면을 조립해 필요한 구현을 넣어 준다.
struct ContentView: View {

    /// 지금 보이는 탭.
    @State private var selectedTab: AppTab = .ledger

    /// Mock 저장소를 한 벌만 만들어 넣은 가계부 홈 상태. 다른 가계부 화면이 생기면 같은 저장소를 넣는다.
    @State private var ledgerHomeViewModel: LedgerHomeViewModel = {
        let transactionRepository = MockTransactionRepository()
        let categoryRepository = MockTransactionCategoryRepository(transactionRepository: transactionRepository)
        let budgetRepository = MockBudgetRepository()

        let fetchMonthlyDailySummaries = FetchMonthlyDailySummariesUseCaseImpl(
            transactionRepository: transactionRepository,
            categoryRepository: categoryRepository
        )

        return LedgerHomeViewModel(
            fetchMonthlyAchievement: FetchMonthlyAchievementUseCaseImpl(
                fetchMonthlyDailySummaries: fetchMonthlyDailySummaries,
                budgetRepository: budgetRepository
            ),
            fetchDailyTransactions: FetchDailyTransactionsUseCaseImpl(
                transactionRepository: transactionRepository,
                categoryRepository: categoryRepository
            )
        )
    }()

    /// 메모리 저장소를 넣은 그룹 홈 상태. 홈과 상세는 같은 글 저장소를 쓴다.
    @State private var groupHomeViewModel: GroupHomeViewModel = {
        let postRepository = InMemoryShouldIBuyPostRepository()

        let makeShouldIBuyDetailViewModel: @MainActor (ShouldIBuyPost.ID) -> ShouldIBuyDetailViewModel = { postID in
            ShouldIBuyDetailViewModel(
                postID: postID,
                observePost: ObservePostUseCaseImpl(repository: postRepository),
                vote: VoteUseCaseImpl(repository: postRepository)
            )
        }

        return GroupHomeViewModel(
            fetchMyGroups: FetchMyGroupsUseCaseImpl(repository: InMemoryGroupRepository()),
            observeVotingPosts: ObserveVotingPostsUseCaseImpl(repository: postRepository),
            vote: VoteUseCaseImpl(repository: postRepository),
            makeShouldIBuyDetailViewModel: makeShouldIBuyDetailViewModel
        )
    }()

    var body: some View {
        TabView(selection: self.$selectedTab) {
            Tab(value: AppTab.ledger) {
                LedgerHomeView(viewModel: self.ledgerHomeViewModel)
            } label: {
                self.tabLabel("가계부", icon: self.selectedTab == .ledger ? .walletFill : .wallet)
            }

            Tab(value: AppTab.share) {
                GroupHomeView(viewModel: self.groupHomeViewModel)
            } label: {
                self.tabLabel("공유", icon: self.selectedTab == .share ? .peopleFill : .people)
            }

            Tab(value: AppTab.my) {
                Text("마이")
            } label: {
                self.tabLabel("마이", icon: self.selectedTab == .my ? .personFill : .person)
            }

            Tab(value: AppTab.addTransaction, role: self.addTransactionRole) {
                Color.clear
            } label: {
                Label {
                    Text("내역 추가")
                } icon: {
                    Image(icon: .plus, size: .s28, color: .brand500)
                }
            }
        }
        .tint(.textIconPrimaryBk)
        // `+`는 탭을 바꾸지 않는다. 눌리면 이전 탭으로 되돌리고 내역 추가만 띄운다.
        .onChange(of: self.selectedTab) { previousTab, tab in
            guard tab == .addTransaction else {
                return
            }

            self.selectedTab = previousTab

            // TODO: 내역 추가 화면이 생기면 여기서 띄우기
        }
    }

    /// 탭 칸의 라벨. 선택된 탭은 채움 아이콘을 넘긴다.
    private func tabLabel(_ title: String, icon: Icon) -> some View {
        Label {
            Text(title)
        } icon: {
            Image(icon: icon, size: .s24)
        }
    }

    /// `+` 탭의 역할. iOS 27부터는 `.prominent`가 탭바 오른쪽에 떨어진 버튼으로 그린다.
    private var addTransactionRole: TabRole {
        if #available(iOS 27.0, *) {
            return .prominent
        }

        return .search
    }
}

// MARK: - AppTab

/// 탭바의 칸.
private enum AppTab: Hashable {

    /// 가계부.
    case ledger

    /// 공유.
    case share

    /// 마이.
    case my

    /// 탭바 오른쪽 `+`. 실제 탭 이동이 아니라, 내역 추가를 띄우는 버튼으로 작동시킴.
    case addTransaction
}

#Preview {
    ContentView()
}
