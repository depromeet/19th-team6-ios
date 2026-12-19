import BudgetDataProvider
import BudgetDomain
import GroupDataProvider
import GroupDomain
import GroupHomeFeature
import LedgerFeature
import ShouldIBuyDataProvider
import ShouldIBuyDomain
import ShouldIBuyFeature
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
        let commentRepository = InMemoryShouldIBuyCommentRepository(summaryRepository: shouldIBuyRepository)
        let profileRepository = InMemoryUserProfileRepository()

        self.register((any TransactionRepository).self) { _ in transactionRepository }
        self.register((any TransactionCategoryRepository).self) { _ in categoryRepository }
        self.register((any BudgetRepository).self) { _ in budgetRepository }
        self.register((any GroupRepository).self) { _ in groupRepository }
        self.register((any ShouldIBuyRepository).self) { _ in shouldIBuyRepository }
        self.register((any ShouldIBuyCommentRepository).self) { _ in commentRepository }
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

        self.register((any FetchMyGroupsUseCase).self) { container in
            FetchMyGroupsUseCaseImpl(repository: container.resolve((any GroupRepository).self))
        }

        self.register((any FetchCommonGroupsUseCase).self) { container in
            FetchCommonGroupsUseCaseImpl(repository: container.resolve((any GroupRepository).self))
        }

        self.register((any ObserveVotingSummariesUseCase).self) { container in
            ObserveVotingSummariesUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any ObserveSummaryUseCase).self) { container in
            ObserveSummaryUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any RefreshSummaryUseCase).self) { container in
            RefreshSummaryUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any VoteUseCase).self) { container in
            VoteUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any FetchCommentsUseCase).self) { container in
            FetchCommentsUseCaseImpl(repository: container.resolve((any ShouldIBuyCommentRepository).self))
        }

        self.register((any PostCommentUseCase).self) { container in
            PostCommentUseCaseImpl(repository: container.resolve((any ShouldIBuyCommentRepository).self))
        }

        self.register((any FetchUserProfileUseCase).self) { container in
            FetchUserProfileUseCaseImpl(repository: container.resolve((any UserProfileRepository).self))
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
                fetchMyGroups: container.resolve((any FetchMyGroupsUseCase).self),
                observeVotingSummaries: container.resolve((any ObserveVotingSummariesUseCase).self),
                fetchUserProfiles: container.resolve((any FetchUserProfilesUseCase).self),
                vote: container.resolve((any VoteUseCase).self),
                makeShouldIBuyDetailViewModel: { id in
                    ShouldIBuyDetailViewModel(
                        id: id,
                        observeSummary: container.resolve((any ObserveSummaryUseCase).self),
                        refreshSummary: container.resolve((any RefreshSummaryUseCase).self),
                        vote: container.resolve((any VoteUseCase).self),
                        fetchUserProfile: container.resolve((any FetchUserProfileUseCase).self),
                        fetchUserProfiles: container.resolve((any FetchUserProfilesUseCase).self),
                        fetchCommonGroups: container.resolve((any FetchCommonGroupsUseCase).self),
                        fetchComments: container.resolve((any FetchCommentsUseCase).self),
                        postComment: container.resolve((any PostCommentUseCase).self)
                    )
                }
            )
        }
    }
}
