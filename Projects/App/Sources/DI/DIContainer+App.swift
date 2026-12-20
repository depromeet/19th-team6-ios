import BudgetDataProvider
import BudgetDomain
import GroupDataProvider
import GroupDomain
import GroupHomeFeature
import LedgerFeature
import ShouldIBuyDataProvider
import ShouldIBuyDomain
import TransactionDataProvider
import TransactionDomain
import UserDataProvider
import UserDomain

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
        let budgetRepository = MockBudgetRepository()
        let groupRepository = InMemoryGroupRepository()
        let shouldIBuyRepository = InMemoryShouldIBuyRepository()
        let profileRepository = InMemoryUserProfileRepository()

        self.register((any TransactionRepository).self) { _ in transactionRepository }
        self.register((any TransactionCategoryRepository).self) { _ in categoryRepository }
        self.register((any BudgetRepository).self) { _ in budgetRepository }
        self.register((any GroupRepository).self) { _ in groupRepository }
        self.register((any ShouldIBuyRepository).self) { _ in shouldIBuyRepository }
        self.register((any UserProfileRepository).self) { _ in profileRepository }
    }

    /// 유스케이스를 등록한다.
    private func registerUseCases() {
        self.register((any FetchMonthlyDailySummariesUseCase).self) { container in
            FetchMonthlyDailySummariesUseCaseImpl(
                transactionRepository: container.resolve((any TransactionRepository).self),
                categoryRepository: container.resolve((any TransactionCategoryRepository).self)
            )
        }

        self.register((any FetchMonthlyAchievementUseCase).self) { container in
            FetchMonthlyAchievementUseCaseImpl(
                fetchMonthlyDailySummaries: container.resolve((any FetchMonthlyDailySummariesUseCase).self),
                budgetRepository: container.resolve((any BudgetRepository).self)
            )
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

        self.register((any RefreshVotingSummariesUseCase).self) { container in
            RefreshVotingSummariesUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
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
                fetchMonthlyAchievement: container.resolve((any FetchMonthlyAchievementUseCase).self),
                fetchDailyTransactions: container.resolve((any FetchDailyTransactionsUseCase).self)
            )
        }

        self.register(GroupHomeViewModel.self) { container in
            GroupHomeViewModel(
                observeVotingSummaries: container.resolve((any ObserveVotingSummariesUseCase).self),
                refreshVotingSummaries: container.resolve((any RefreshVotingSummariesUseCase).self),
                fetchUserProfiles: container.resolve((any FetchUserProfilesUseCase).self),
                vote: container.resolve((any VoteUseCase).self)
            )
        }
    }
}
