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

    /// 메모리 저장소를 넣은 그룹 홈 상태. 글 가져오기와 투표는 같은 글 저장소를 쓴다.
    @State private var groupHomeViewModel: GroupHomeViewModel = {
        let postRepository = InMemoryShouldIBuyPostRepository()

        return GroupHomeViewModel(
            fetchMyGroups: FetchMyGroupsUseCaseImpl(repository: InMemoryGroupRepository()),
            fetchVotingPosts: FetchVotingPostsUseCaseImpl(repository: postRepository),
            vote: VoteUseCaseImpl(repository: postRepository)
        )
    }()

    var body: some View {
        TabView(selection: self.$selectedTab) {
            Tab(value: AppTab.ledger) {
                LedgerHomeView(viewModel: self.ledgerHomeViewModel)
            } label: {
                self.tabLabel("가계부", icon: self.selectedTab == .ledger ? .walletFill : .wallet)
            }

            Tab(value: AppTab.group) {
                GroupHomeView(viewModel: self.groupHomeViewModel)
            } label: {
                self.tabLabel("그룹", icon: self.selectedTab == .group ? .peopleFill : .people)
            }

            Tab(value: AppTab.community) {
                CommunityPlaceholderView()
            } label: {
                self.tabLabel("커뮤니티", icon: .chat)
            }

            Tab(value: AppTab.my) {
                MyPlaceholderView()
            } label: {
                self.tabLabel("마이", icon: self.selectedTab == .my ? .personFill : .person)
            }
        }
        .tint(.textIconPrimaryBk)
    }

    /// 탭 칸의 이름과 아이콘을 표시한다.
    private func tabLabel(_ title: String, icon: Icon) -> some View {
        Label {
            Text(title)
        } icon: {
            Image(icon: icon, size: .s24)
        }
    }
}

// MARK: - AppTab

/// 탭바의 칸.
private enum AppTab: Hashable {

    /// 가계부.
    case ledger

    /// 그룹.
    case group

    /// 커뮤니티.
    case community

    /// 마이.
    case my
}

// MARK: - CommunityPlaceholderView

// TODO: 커뮤니티 화면이 생기면 이 임시 뷰를 교체하기. 지금은 일단 여기 둔다.
private struct CommunityPlaceholderView: View {

    var body: some View {
        Text("커뮤니티")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .bottomTrailing) {
                GlassAddButton(accessibilityLabel: "커뮤니티 글 작성", tint: Constants.communityPostButtonTint) {
                    // TODO: 커뮤니티 글 작성 화면이 생기면 여기서 띄우기
                }
                .padding([.bottom, .trailing], .s16)
            }
    }
}

// MARK: - MyPlaceholderView

// TODO: 커뮤니티 화면이 생기면 이 임시 뷰를 교체하기. 지금은 일단 여기 둔다.
private struct MyPlaceholderView: View {

    var body: some View {
        Text("마이")
    }
}

// MARK: - Constants

/// 커뮤니티 임시 화면의 버튼 색.
private enum Constants {

    // TODO: 글 작성 버튼 색이 정해지면 DS에서 가져다 쓰기. 지금은 여기에 둔다.
    static let communityPostButtonTint = Color(red: 106 / 255, green: 135 / 255, blue: 202 / 255)
}

#Preview {
    ContentView()
}
