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
struct ContentView {

    /// 지금 보이는 탭.
    @State private var selectedTab: AppTab = .ledger

    /// 투표 작성 화면을 표시하는지 나타냅니다.
    @State private var isPollComposePresented = false

    /// 한 번의 작성 화면 진입 동안 사용하는 뷰 모델입니다.
    @State private var shouldIBuyComposeViewModel: ShouldIBuyComposeViewModel?

    /// 그룹 홈의 글 조회·투표와 투표 등록이 같이 쓰는 저장소.
    private let postRepository: InMemoryShouldIBuyPostRepository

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

    /// 메모리 저장소를 넣은 그룹 홈 상태.
    @State private var groupHomeViewModel: GroupHomeViewModel

    /// 글 저장소 하나를 만들어 그룹 홈에 넣는다.
    init() {
        let postRepository = InMemoryShouldIBuyPostRepository()
        self.postRepository = postRepository
        self._groupHomeViewModel = State(initialValue: GroupHomeViewModel(
            fetchMyGroups: FetchMyGroupsUseCaseImpl(repository: InMemoryGroupRepository()),
            fetchVotingPosts: FetchVotingPostsUseCaseImpl(repository: postRepository),
            vote: VoteUseCaseImpl(repository: postRepository)
        ))
    }
}

// MARK: - View

extension ContentView: View {

    /// 앱의 탭과 투표 작성 화면으로 이동하는 경로입니다.
    var body: some View {
        NavigationStack {
            self.tabs
                .toolbarVisibility(.hidden, for: .navigationBar)
                .navigationDestination(isPresented: self.$isPollComposePresented) {
                    if let shouldIBuyComposeViewModel = self.shouldIBuyComposeViewModel {
                        ShouldIBuyComposeView(
                            viewModel: shouldIBuyComposeViewModel,
                            groups: [
                                .init(id: "savings", name: "우리의 절약방", members: "서연, 주열, 지환"),
                                .init(id: "independent", name: "자취생 모임", members: "태훈, 채연, 대훈 외 2명"),
                                .init(id: "dpm", name: "디프만", members: "윤재, 휘주, 서연 외 4명")
                            ],
                            authorName: "홍길동",
                            authorImageName: "ShouldIBuySampleAuthor",
                            groupImageNames: [
                                "savings": "ShouldIBuyGroupSavings",
                                "independent": "ShouldIBuyGroupIndependent",
                                "dpm": "ShouldIBuyGroupDPM"
                            ]
                        )
                        .toolbarVisibility(.visible, for: .navigationBar)
                    }
                }
        }
    }

    /// 앱의 하단 탭을 구성합니다.
    private var tabs: some View {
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
            self.openShouldIBuyCompose()
        }
    }

    /// 투표 작성 세션을 새로 만들고 앱 저장소와 연결합니다.
    private func openShouldIBuyCompose() {
        let registerShouldIBuyPoll = RegisterShouldIBuyPollUseCaseImpl(
            shouldIBuyPollRepository: self.postRepository
        )
        self.shouldIBuyComposeViewModel = ShouldIBuyComposeViewModel(registerShouldIBuyPoll: registerShouldIBuyPoll)
        self.isPollComposePresented = true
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
