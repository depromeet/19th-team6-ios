import BudgetDataProvider
import BudgetDomain
import GroupDataProvider
import GroupDomain
import GroupHomeFeature
import LedgerFeature
import Network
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
    /// 살까말까와 댓글은 서버에서 가져오고, 나머지는 아직 서버에 연결하지 않아 샘플을 쓴다.
    private func registerRepositories() {
        let client = APIClient(baseURL: AppServer.baseURL, accessTokenProvider: FixedAccessTokenProvider())
        let transactionRepository = MockTransactionRepository()
        let categoryRepository = MockTransactionCategoryRepository(transactionRepository: transactionRepository)
        let budgetRepository = MockBudgetRepository(
            transactionRepository: transactionRepository,
            categoryRepository: categoryRepository
        )
        let groupRepository = InMemoryGroupRepository()
        let shouldIBuyRepository = RemoteShouldIBuyRepository(client: client)
        let commentRepository = RemoteShouldIBuyCommentRepository(client: client)

        self.register((any TransactionRepository).self) { _ in transactionRepository }
        self.register((any TransactionCategoryRepository).self) { _ in categoryRepository }
        self.register((any BudgetRepository).self) { _ in budgetRepository }
        self.register((any GroupRepository).self) { _ in groupRepository }
        self.register((any ShouldIBuyRepository).self) { _ in shouldIBuyRepository }
        self.register((any ShouldIBuyCommentRepository).self) { _ in commentRepository }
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

        self.register((any ObserveSummaryUseCase).self) { container in
            ObserveSummaryUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any LoadSummaryUseCase).self) { container in
            LoadSummaryUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any VoteUseCase).self) { container in
            VoteUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any CloseVoteUseCase).self) { container in
            CloseVoteUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any DeleteShouldIBuyUseCase).self) { container in
            DeleteShouldIBuyUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any FetchCommentsUseCase).self) { container in
            FetchCommentsUseCaseImpl(repository: container.resolve((any ShouldIBuyCommentRepository).self))
        }

        self.register((any PostCommentUseCase).self) { container in
            PostCommentUseCaseImpl(
                commentRepository: container.resolve((any ShouldIBuyCommentRepository).self),
                shouldIBuyRepository: container.resolve((any ShouldIBuyRepository).self)
            )
        }

        self.register((any DeleteCommentUseCase).self) { container in
            DeleteCommentUseCaseImpl(
                commentRepository: container.resolve((any ShouldIBuyCommentRepository).self),
                shouldIBuyRepository: container.resolve((any ShouldIBuyRepository).self)
            )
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

        self.register(GroupHomeViewModel.self) { container in
            GroupHomeViewModel(
                observeVotingSummaries: container.resolve((any ObserveVotingSummariesUseCase).self),
                loadVotingSummaries: container.resolve((any LoadVotingSummariesUseCase).self),
                vote: container.resolve((any VoteUseCase).self),
                makeShouldIBuyDetailViewModel: { id in
                    ShouldIBuyDetailViewModel(
                        id: id,
                        observeSummary: container.resolve((any ObserveSummaryUseCase).self),
                        loadSummary: container.resolve((any LoadSummaryUseCase).self),
                        vote: container.resolve((any VoteUseCase).self),
                        fetchComments: container.resolve((any FetchCommentsUseCase).self),
                        postComment: container.resolve((any PostCommentUseCase).self),
                        deleteComment: container.resolve((any DeleteCommentUseCase).self),
                        closeVote: container.resolve((any CloseVoteUseCase).self),
                        deleteShouldIBuy: container.resolve((any DeleteShouldIBuyUseCase).self)
                    )
                }
            )
        }
    }
}
