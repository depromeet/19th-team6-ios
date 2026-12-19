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
        let shouldIBuyPostRepository = InMemoryShouldIBuyPostRepository()

        self.register((any TransactionRepository).self) { _ in transactionRepository }
        self.register((any TransactionCategoryRepository).self) { _ in categoryRepository }
        self.register((any BudgetRepository).self) { _ in budgetRepository }
        self.register((any GroupRepository).self) { _ in groupRepository }
        self.register((any ShouldIBuyPostRepository).self) { _ in shouldIBuyPostRepository }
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

        self.register((any AddTransactionsUseCase).self) { container in
            AddTransactionsUseCaseImpl(repository: container.resolve((any TransactionRepository).self))
        }

        self.register((any FetchTransactionCategoriesUseCase).self) { container in
            FetchTransactionCategoriesUseCaseImpl(repository: container
                .resolve((any TransactionCategoryRepository).self))
        }

        self.register((any FetchMyGroupsUseCase).self) { container in
            FetchMyGroupsUseCaseImpl(repository: container.resolve((any GroupRepository).self))
        }

        self.register((any FetchVotingPostsUseCase).self) { container in
            FetchVotingPostsUseCaseImpl(repository: container.resolve((any ShouldIBuyPostRepository).self))
        }

        self.register((any VoteUseCase).self) { container in
            VoteUseCaseImpl(repository: container.resolve((any ShouldIBuyPostRepository).self))
        }
    }

    /// 화면 상태를 등록한다.
    private func registerViewModels() {
        self.register(LedgerHomeViewModel.self) { container in
            LedgerHomeViewModel(
                fetchMonthlyAchievement: container.resolve((any FetchMonthlyAchievementUseCase).self),
                fetchDailyTransactions: container.resolve((any FetchDailyTransactionsUseCase).self),
                makeAddTransactionViewModel: { recordDate in
                    AddTransactionViewModel(
                        recordDate: recordDate,
                        addTransactions: container.resolve((any AddTransactionsUseCase).self),
                        fetchTransactionCategories: container.resolve((any FetchTransactionCategoriesUseCase).self)
                    )
                }
            )
        }

        self.register(GroupHomeViewModel.self) { container in
            GroupHomeViewModel(
                fetchMyGroups: container.resolve((any FetchMyGroupsUseCase).self),
                fetchVotingPosts: container.resolve((any FetchVotingPostsUseCase).self),
                vote: container.resolve((any VoteUseCase).self)
            )
        }
    }
}
