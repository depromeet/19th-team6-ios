import Foundation

import BudgetDataProvider
import BudgetDomain
import GroupDataProvider
import GroupDomain
import GroupHomeFeature
import LedgerFeature
import MoongChiNetwork
import ShouldIBuyDataProvider
import ShouldIBuyDomain
import TransactionDataProvider
import TransactionDomain
import UserDataProvider
import UserDomain
import ShouldIBuyCreateFeature

extension DIContainer {

    /// 앱이 쓰는 의존성을 모두 등록한다.
    func registerAppDependencies() {
        self.registerRepositories()
        self.registerUseCases()
        self.registerViewModels()
    }

    /// 저장소를 등록한다. 앱 전체가 한 벌을 함께 쓴다.
    private func registerRepositories() {
        let transactionRepository = MockTransactionRepository()
        let categoryRepository = MockTransactionCategoryRepository(transactionRepository: transactionRepository)
        let budgetRepository = MockBudgetRepository(
            transactionRepository: transactionRepository,
            categoryRepository: categoryRepository
        )
        let client = APIClient(baseURL: AppServer.baseURL, accessTokenProvider: FixedAccessTokenProvider())
        let groupRepository = RemoteGroupRepository(client: client)
        // 로그인 연동 전에는 샘플 프로필을 현재 사용자로 사용한다.
        let currentUser = UserProfile(id: UUID().uuidString, nickname: "나", imageURL: nil)
        let shouldIBuyRepository = InMemoryShouldIBuyRepository(currentUserID: currentUser.id) {
            try await RemoteVoteCreationRepository.loadMine(client: client)
        }
        let profileRepository = InMemoryUserProfileRepository(
            profiles: InMemoryUserProfileRepository.sampleProfiles + [currentUser]
        )

        self.register((any ProductPreviewRepository).self) { _ in LinkPresentationPreviewRepository() }
        self.register((any TransactionRepository).self) { _ in transactionRepository }
        self.register((any TransactionCategoryRepository).self) { _ in categoryRepository }
        self.register((any BudgetRepository).self) { _ in budgetRepository }
        self.register((any GroupRepository).self) { _ in groupRepository }
        let writer = RemoteVoteCreationRepository(client: client) { post in
            await shouldIBuyRepository.insert(post)
        }
        self.register((any VoteCreationRepository).self) { _ in writer }
        self.register((any ShouldIBuyRepository).self) { _ in shouldIBuyRepository }
        self.register((any UserProfileRepository).self) { _ in profileRepository }
    }

    /// 유스케이스를 등록한다.
    private func registerUseCases() {
        self.register((any FetchDailyAchievementsUseCase).self) { container in
            FetchDailyAchievementsUseCaseImpl(budgetRepository: container.resolve((any BudgetRepository).self))
        }

        self.register((any FetchDailyTransactionsUseCase).self) { container in
            FetchDailyTransactionsUseCaseImpl(
                transactionRepository: container.resolve((any TransactionRepository).self),
                categoryRepository: container.resolve((any TransactionCategoryRepository).self)
            )
        }

        self.register((any ObserveVotingSummariesUseCase).self) { container in
            ObserveVotingSummariesUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any LoadVotingSummariesUseCase).self) { container in
            LoadVotingSummariesUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any FetchMyGroupsUseCase).self) { container in
            FetchMyGroupsUseCaseImpl(repository: container.resolve((any GroupRepository).self))
        }

        self.register((any FetchProductPreviewUseCase).self) { container in
            FetchProductPreviewUseCaseImpl(repository: container.resolve((any ProductPreviewRepository).self))
        }
        self.register((any CreateShouldIBuyUseCase).self) { container in
            CreateShouldIBuyUseCaseImpl(repository: container.resolve((any VoteCreationRepository).self))
        }
        self.register((any VoteUseCase).self) { container in
            VoteUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any FetchUserProfilesUseCase).self) { container in
            FetchUserProfilesUseCaseImpl(repository: container.resolve((any UserProfileRepository).self))
        }
    }

    /// 화면 상태를 등록한다.
    private func registerViewModels() {
        self.register(LedgerHomeViewModel.self) { container in
            LedgerHomeViewModel(
                fetchDailyAchievements: container.resolve((any FetchDailyAchievementsUseCase).self),
                fetchDailyTransactions: container.resolve((any FetchDailyTransactionsUseCase).self)
            )
        }

        self.register(ShouldIBuyViewModel.self) { container in
            ShouldIBuyViewModel(fetchMyGroups: container.resolve((any FetchMyGroupsUseCase).self),
                                createShouldIBuy: container.resolve((any CreateShouldIBuyUseCase).self),
                                fetchPreview: container.resolve((any FetchProductPreviewUseCase).self))
        }
        self.register(GroupHomeViewModel.self) { container in
            GroupHomeViewModel(
                observeVotingSummaries: container.resolve((any ObserveVotingSummariesUseCase).self),
                loadVotingSummaries: container.resolve((any LoadVotingSummariesUseCase).self),
                fetchUserProfiles: container.resolve((any FetchUserProfilesUseCase).self),
                vote: container.resolve((any VoteUseCase).self)
            )
        }
    }
}
