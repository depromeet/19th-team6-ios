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

    /// 가계부 화면들이 같이 쓰는 내역 저장소. 앱 전체에 한 벌만 둔다.
    private static let transactionRepository = MockTransactionRepository()

    /// 가계부 화면들이 같이 쓰는 카테고리 저장소.
    private static let categoryRepository =
        MockTransactionCategoryRepository(transactionRepository: transactionRepository)

    /// 내역추가 화면을 띄웠는지.
    @State private var isShowingAddTransaction = false

    /// 내역추가에서 방금 기록한 내역. 화면이 닫히면 홈에 넘긴다.
    @State private var addedTransactionIDs: [TransactionDomain.Transaction.ID] = []

    /// 앱 아래에 띄울 토스트 글자.
    @State private var toastMessage: String?

    /// Mock 저장소를 한 벌만 만들어 넣은 가계부 홈 상태. 다른 가계부 화면이 생기면 같은 저장소를 넣는다.
    @State private var ledgerHomeViewModel: LedgerHomeViewModel = {
        let transactionRepository = Self.transactionRepository
        let categoryRepository = Self.categoryRepository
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
            ),
            budgetRepository: budgetRepository
        )
    }()

    private static let postRepository = InMemoryShouldIBuyPostRepository()

    /// 채팅방 대화 저장소. 앱 전체에 한 벌만 둔다.
    @State private var chatStore = ChatStore()

    @State private var publishedPostID: ShouldIBuyPost.ID?

    /// 메모리 저장소를 넣은 그룹 홈 상태. 글 가져오기와 투표는 같은 글 저장소를 쓴다.
    @State private var groupHomeViewModel: GroupHomeViewModel = {
        let postRepository = Self.postRepository

        return GroupHomeViewModel(
            fetchMyGroups: FetchMyGroupsUseCaseImpl(repository: InMemoryGroupRepository()),
            fetchVotingPosts: FetchVotingPostsUseCaseImpl(repository: postRepository),
            vote: VoteUseCaseImpl(repository: postRepository),
            closeVoting: CloseVotingUseCaseImpl(repository: postRepository)
        )
    }()

    var body: some View {
        TabView(selection: self.$selectedTab) {
            Tab(value: AppTab.ledger) {
                LedgerHomeView(viewModel: self.ledgerHomeViewModel) {
                    self.isShowingAddTransaction = true
                }
            } label: {
                self.tabLabel("가계부", icon: self.selectedTab == .ledger ? .walletFill : .wallet)
            }

            Tab(value: AppTab.group) {
                GroupHomeView(viewModel: self.groupHomeViewModel) { group in
                    AnyView(ChatRoomView(group: group, environment: self.chatRoomEnvironment))
                }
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
        .fullScreenCover(isPresented: self.$isShowingAddTransaction, onDismiss: {
            let ids = self.addedTransactionIDs
            guard !ids.isEmpty else {
                return
            }

            self.addedTransactionIDs = []
            self.toastMessage = ids.count == 1 ? "내역을 기록했어요" : "\(ids.count)개 내역을 기록했어요"
            Task {
                await self.ledgerHomeViewModel.didAddTransactions(ids: ids)
            }
        }) {
            AddTransactionView(
                viewModel: AddTransactionViewModel(
                    transactionRepository: Self.transactionRepository,
                    categoryRepository: Self.categoryRepository
                )
            ) { ids in
                self.addedTransactionIDs = ids
            }
        }
        .fullScreenCover(isPresented: self.$groupHomeViewModel.isShowingCompose, onDismiss: {
            guard let postID = self.publishedPostID else { return }
            self.publishedPostID = nil
            Task {
                await self.groupHomeViewModel.didPublishPost(id: postID)
                self.toastMessage = "살까말까를 올렸어요"
            }
            self.simulateFriendVotes(postID: postID)
        }) {
            ShouldIBuyComposeView(groups: self.groupHomeViewModel.groups) { posts in
                await Self.postRepository.prepend(posts)
                self.publishedPostID = posts.first?.id
            }
        }
        .dsToast(self.$toastMessage, bottomPadding: 96)
        .task {
            await LocalNotifications.shared.requestAuthorization()
        }
        .onChange(of: LocalNotifications.shared.tappedRoomID) { _, roomID in
            guard let roomID else { return }
            self.selectedTab = .group
            self.groupHomeViewModel.openGroup(id: roomID)
            LocalNotifications.shared.tappedRoomID = nil
        }
        .onChange(of: LocalNotifications.shared.tappedPostID) { _, postID in
            guard let postID else { return }
            self.selectedTab = .group
            self.groupHomeViewModel.openPost(id: postID)
            LocalNotifications.shared.tappedPostID = nil
        }
    }

    /// 내가 올린 살까말까에 친구들이 5초, 10초 뒤 투표한다. 표 수를 바로 바꾸고 알림을 띄운다.
    private func simulateFriendVotes(postID: String) {
        let votes: [(delay: Int, name: String, choice: VoteStatus.Choice)] = [
            (5, "서연", .first),
            (5, "태훈", .second)
        ]
        let groupHomeViewModel = self.groupHomeViewModel
        Task { @MainActor in
            for vote in votes {
                try? await Task.sleep(for: .seconds(vote.delay))
                await Self.postRepository.addFriendVote(postID: postID, choice: vote.choice)
                await groupHomeViewModel.reloadPosts()
                guard let post = groupHomeViewModel.posts.first(where: { $0.id == postID }) else { return }
                let choiceText = switch (post.voteType, vote.choice) {
                case (.single, .first): "사"
                case (.single, .second): "사지마"
                case (.choice, .first): "A"
                case (.choice, .second): "B"
                }
                LocalNotifications.shared.notify(
                    title: post.groupName,
                    body: "\(vote.name)님이 '\(post.title)'에 \(choiceText)로 투표했어요",
                    postID: postID
                )
            }
        }
    }

    /// 채팅방 화면들에 넣을 저장소 묶음.
    private var chatRoomEnvironment: ChatRoomEnvironment {
        let groupHomeViewModel = self.groupHomeViewModel
        return ChatRoomEnvironment(
            chatStore: self.chatStore,
            postRepository: Self.postRepository,
            transactionRepository: Self.transactionRepository,
            categoryRepository: Self.categoryRepository,
            reloadGroupHome: { await groupHomeViewModel.reloadPosts() }
        )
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
