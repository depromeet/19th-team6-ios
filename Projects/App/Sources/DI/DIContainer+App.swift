import BudgetDataProvider
import BudgetDomain
import GroupDataProvider
import GroupDomain
import GroupHomeFeature
import LedgerFeature
import MoongChiNetwork
import ShouldIBuyCreateFeature
import ShouldIBuyDataProvider
import ShouldIBuyDomain
import ShouldIBuyFeature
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
        let client = APIClient(baseURL: AppServer.baseURL, accessTokenProvider: FixedAccessTokenProvider())
        let transactionRepository = RemoteTransactionRepository(client: client)
        let categoryRepository = RemoteTransactionCategoryRepository(client: client)
        let budgetRepository = RemoteBudgetRepository(client: client)
        let groupRepository = RemoteGroupRepository(client: client)
        let entryRepository = InMemoryGroupRepository()
        let shouldIBuyRepository = RemoteShouldIBuyRepository(client: client)
        let commentRepository = RemoteShouldIBuyCommentRepository(client: client)

        self.register((any ProductPreviewRepository).self) { _ in LinkPresentationPreviewRepository() }
        self.register((any VoteCreationRepository).self) { _ in shouldIBuyRepository }
        self.register((any TransactionRepository).self) { _ in transactionRepository }
        self.register((any TransactionCategoryRepository).self) { _ in categoryRepository }
        self.register((any BudgetRepository).self) { _ in budgetRepository }
        self.register((any GroupEntryRepository).self) { _ in entryRepository }
        self.register((any GroupRepository).self) { _ in groupRepository }
        self.register((any ShouldIBuyRepository).self) { _ in shouldIBuyRepository }
        self.register((any ShouldIBuyCommentRepository).self) { _ in commentRepository }
    }

    /// 유스케이스를 등록한다.
    private func registerUseCases() {
        self.register((any CreateGroupUseCase).self) { container in
            CreateGroupUseCaseImpl(repository: container.resolve((any GroupEntryRepository).self))
        }

        self.register((any JoinGroupUseCase).self) { container in
            JoinGroupUseCaseImpl(repository: container.resolve((any GroupEntryRepository).self))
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

        self.register((any FetchDailyAchievementsUseCase).self) { container in
            FetchDailyAchievementsUseCaseImpl(budgetRepository: container.resolve((any BudgetRepository).self))
        }

        self.register((any FetchMonthlyTransactionsUseCase).self) { container in
            FetchMonthlyTransactionsUseCaseImpl(
                transactionRepository: container.resolve((any TransactionRepository).self)
            )
        }

        self.register((any ObserveVotingSummariesUseCase).self) { container in
            ObserveVotingSummariesUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any LoadVotingSummariesUseCase).self) { container in
            LoadVotingSummariesUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any ObserveSummaryUseCase).self) { container in
            ObserveSummaryUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any LoadSummaryUseCase).self) { container in
            LoadSummaryUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any FetchCommentsUseCase).self) { container in
            FetchCommentsUseCaseImpl(repository: container.resolve((any ShouldIBuyCommentRepository).self))
        }

        self.register((any VoteUseCase).self) { container in
            VoteUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }
    }

    /// 화면 상태를 등록한다.
    private func registerViewModels() {
        self.register(LedgerHomeViewModel.self) { container in
            LedgerHomeViewModel(
                fetchDailyAchievementsUseCase: container.resolve((any FetchDailyAchievementsUseCase).self),
                fetchMonthlyTransactionsUseCase: container.resolve((any FetchMonthlyTransactionsUseCase).self)
            )
        }

        self.register(GroupHomeViewModel.self) { container in
            GroupHomeViewModel(
                observeVotingSummariesUseCase: container.resolve((any ObserveVotingSummariesUseCase).self),
                loadVotingSummariesUseCase: container.resolve((any LoadVotingSummariesUseCase).self),
                voteUseCase: container.resolve((any VoteUseCase).self),
                makeCreateChatViewModel: {
                    CreateChatViewModel(createGroupUseCase: container.resolve((any CreateGroupUseCase).self))
                },
                makeJoinChatViewModel: {
                    JoinChatViewModel(joinGroupUseCase: container.resolve((any JoinGroupUseCase).self))
                },
                makeShouldIBuyDetailViewModel: { id in
                    ShouldIBuyDetailViewModel(
                        id: id,
                        observeSummaryUseCase: container.resolve((any ObserveSummaryUseCase).self),
                        loadSummaryUseCase: container.resolve((any LoadSummaryUseCase).self),
                        fetchCommentsUseCase: container.resolve((any FetchCommentsUseCase).self)
                    )
                }
            )
        }
    }
}

extension DIContainer {

    func makeComposer(comparison: Bool) -> ShouldIBuyViewModel {
        ShouldIBuyViewModel(
            comparison: comparison,
            fetchMyGroupsUseCase: self.resolve((any FetchMyGroupsUseCase).self),
            createShouldIBuyUseCase: self.resolve((any CreateShouldIBuyUseCase).self),
            fetchPreviewUseCase: self.resolve((any FetchProductPreviewUseCase).self)
        )
    }
}
