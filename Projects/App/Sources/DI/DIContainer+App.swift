import Foundation

import BudgetDataProvider
import BudgetDomain
import CategoryFeature
import GroupDataProvider
import GroupDomain
import GroupHomeFeature
import LedgerFeature
import LoginFeature
import MoongChiNetwork
import MyPageFeature
import ShouldIBuyCreateFeature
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
        let client = APIClient(baseURL: AppServer.baseURL, accessTokenProvider: FixedAccessTokenProvider())
        let transactionRepository = PublishingTransactionRepository(
            dataSource: RemoteTransactionDataSource(client: client)
        )
        let categoryRepository = RemoteTransactionCategoryRepository(client: client)
        let favoriteRepository = RemoteFavoriteTransactionRepository(client: client)
        let budgetRepository = RemoteBudgetRepository(client: client)
        let groupRepository = RemoteGroupRepository(client: client)
        let shouldIBuyRepository = PublishingShouldIBuyRepository(
            dataSource: RemoteShouldIBuyDataSource(client: client)
        )
        let commentRepository = RemoteShouldIBuyCommentRepository(client: client)
        let serviceDocumentRepository = RemoteServiceDocumentRepository(client: client)

        self.register((any ProductPreviewRepository).self) { _ in LinkPresentationPreviewRepository() }
        self.register((any VoteCreationRepository).self) { _ in shouldIBuyRepository }
        self.register((any TransactionRepository).self) { _ in transactionRepository }
        self.register((any TransactionCategoryRepository).self) { _ in categoryRepository }
        self.register((any FavoriteTransactionRepository).self) { _ in favoriteRepository }
        self.register((any BudgetRepository).self) { _ in budgetRepository }
        self.register((any GroupEntryRepository).self) { _ in groupRepository }
        self.register((any GroupRepository).self) { _ in groupRepository }
        self.register((any ShouldIBuyRepository).self) { _ in shouldIBuyRepository }
        self.register((any ShouldIBuyCommentRepository).self) { _ in commentRepository }
        self.register((any ServiceDocumentRepository).self) { _ in serviceDocumentRepository }
    }

    /// 유스케이스를 등록한다.
    private func registerUseCases() {
        let pendingVoteStore = PendingVoteStore()
        let voteUseCase = VoteUseCaseImpl(
            repository: self.resolve((any ShouldIBuyRepository).self),
            pendingVotes: pendingVoteStore
        )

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

        self.register((any FetchMonthlyBudgetUseCase).self) { container in
            FetchMonthlyBudgetUseCaseImpl(budgetRepository: container.resolve((any BudgetRepository).self))
        }

        self.register((any SaveMonthlyBudgetUseCase).self) { container in
            SaveMonthlyBudgetUseCaseImpl(budgetRepository: container.resolve((any BudgetRepository).self))
        }

        self.register((any ObserveMonthlyTransactionsUseCase).self) { container in
            ObserveMonthlyTransactionsUseCaseImpl(
                transactionRepository: container.resolve((any TransactionRepository).self)
            )
        }

        self.register((any LoadMonthlyTransactionsUseCase).self) { container in
            LoadMonthlyTransactionsUseCaseImpl(
                transactionRepository: container.resolve((any TransactionRepository).self)
            )
        }

        self.register((any FetchRecentTransactionsUseCase).self) { container in
            FetchRecentTransactionsUseCaseImpl(
                transactionRepository: container.resolve((any TransactionRepository).self)
            )
        }

        self.register((any AddTransactionsUseCase).self) { container in
            AddTransactionsUseCaseImpl(transactionRepository: container.resolve((any TransactionRepository).self))
        }

        self.register((any UpdateTransactionUseCase).self) { container in
            UpdateTransactionUseCaseImpl(transactionRepository: container.resolve((any TransactionRepository).self))
        }

        self.register((any DeleteTransactionUseCase).self) { container in
            DeleteTransactionUseCaseImpl(transactionRepository: container.resolve((any TransactionRepository).self))
        }

        self.register((any FetchTransactionCategoriesUseCase).self) { container in
            FetchTransactionCategoriesUseCaseImpl(
                categoryRepository: container.resolve((any TransactionCategoryRepository).self)
            )
        }

        self.register((any AddTransactionCategoryUseCase).self) { container in
            AddTransactionCategoryUseCaseImpl(
                categoryRepository: container.resolve((any TransactionCategoryRepository).self)
            )
        }

        self.register((any UpdateTransactionCategoryUseCase).self) { container in
            UpdateTransactionCategoryUseCaseImpl(
                categoryRepository: container.resolve((any TransactionCategoryRepository).self),
                transactionRepository: container.resolve((any TransactionRepository).self)
            )
        }

        self.register((any DeleteTransactionCategoryUseCase).self) { container in
            DeleteTransactionCategoryUseCaseImpl(
                categoryRepository: container.resolve((any TransactionCategoryRepository).self),
                transactionRepository: container.resolve((any TransactionRepository).self)
            )
        }

        self.register((any FetchFavoriteTransactionsUseCase).self) { container in
            FetchFavoriteTransactionsUseCaseImpl(
                favoriteRepository: container.resolve((any FavoriteTransactionRepository).self)
            )
        }

        self.register((any AddFavoriteTransactionUseCase).self) { container in
            AddFavoriteTransactionUseCaseImpl(
                favoriteRepository: container.resolve((any FavoriteTransactionRepository).self)
            )
        }

        self.register((any UpdateFavoriteTransactionUseCase).self) { container in
            UpdateFavoriteTransactionUseCaseImpl(
                favoriteRepository: container.resolve((any FavoriteTransactionRepository).self)
            )
        }

        self.register((any DeleteFavoriteTransactionUseCase).self) { container in
            DeleteFavoriteTransactionUseCaseImpl(
                favoriteRepository: container.resolve((any FavoriteTransactionRepository).self)
            )
        }

        self.register((any ObserveVotingSummariesUseCase).self) { container in
            ObserveVotingSummariesUseCaseImpl(
                repository: container.resolve((any ShouldIBuyRepository).self),
                pendingVotes: pendingVoteStore
            )
        }

        self.register((any LoadVotingSummariesUseCase).self) { container in
            LoadVotingSummariesUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any ObserveSummaryUseCase).self) { container in
            ObserveSummaryUseCaseImpl(
                repository: container.resolve((any ShouldIBuyRepository).self),
                pendingVotes: pendingVoteStore
            )
        }

        self.register((any LoadSummaryUseCase).self) { container in
            LoadSummaryUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any FetchCommentsUseCase).self) { container in
            FetchCommentsUseCaseImpl(repository: container.resolve((any ShouldIBuyCommentRepository).self))
        }

        self.register((any VoteUseCase).self) { _ in voteUseCase }

        self.register((any CloseVoteUseCase).self) { container in
            CloseVoteUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any DeleteShouldIBuyUseCase).self) { container in
            DeleteShouldIBuyUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any PostCommentUseCase).self) { container in
            PostCommentUseCaseImpl(repository: container.resolve((any ShouldIBuyCommentRepository).self))
        }

        self.register((any DeleteCommentUseCase).self) { container in
            DeleteCommentUseCaseImpl(repository: container.resolve((any ShouldIBuyCommentRepository).self))
        }

        self.register((any FetchServiceDocumentUseCase).self) { container in
            FetchServiceDocumentUseCaseImpl(repository: container.resolve((any ServiceDocumentRepository).self))
        }
    }

    /// 화면 상태를 등록한다.
    private func registerViewModels() {
        self.register(LedgerHomeViewModel.self) { container in
            LedgerHomeViewModel(
                observeMonthlyTransactionsUseCase: container.resolve((any ObserveMonthlyTransactionsUseCase).self),
                loadMonthlyTransactionsUseCase: container.resolve((any LoadMonthlyTransactionsUseCase).self),
                fetchMonthlyBudgetUseCase: container.resolve((any FetchMonthlyBudgetUseCase).self),
                saveMonthlyBudgetUseCase: container.resolve((any SaveMonthlyBudgetUseCase).self),
                makeEditTransactionViewModel: container.makeEditTransactionViewModel(transaction:)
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
                        voteUseCase: container.resolve((any VoteUseCase).self),
                        fetchCommentsUseCase: container.resolve((any FetchCommentsUseCase).self),
                        postCommentUseCase: container.resolve((any PostCommentUseCase).self),
                        deleteCommentUseCase: container.resolve((any DeleteCommentUseCase).self),
                        closeVoteUseCase: container.resolve((any CloseVoteUseCase).self),
                        deleteShouldIBuyUseCase: container.resolve((any DeleteShouldIBuyUseCase).self)
                    )
                }
            )
        }
    }
}

// MARK: - 띄울 때 값을 받는 화면

extension DIContainer {

    // TODO: #97에서 로그인을 붙이면 받은 토큰을 공용 AccessTokenProvider에 저장하고, 가입도 공용 client를 쓰게 바꾼다.
    /// 회원가입 화면의 상태를 만든다. 소셜 인증을 마친 쪽이 신규 회원일 때만 부른다.
    /// 앱이 공유하는 저장소는 개발용 고정 토큰을 쓰므로, 방금 인증한 회원의 토큰을 받아 통로를 따로 만든다.
    func makeSignUpViewModel(accessTokenProvider: any AccessTokenProvider) -> SignUpViewModel {
        let client = APIClient(baseURL: AppServer.baseURL, accessTokenProvider: accessTokenProvider)
        let repository = RemoteSignUpRepository(client: client)
        return SignUpViewModel(
            signUpUseCase: SignUpUseCaseImpl(repository: repository),
            fetchServiceDocumentUseCase: self.resolve((any FetchServiceDocumentUseCase).self)
        )
    }

    /// 내역추가 화면의 상태를 만든다. 띄우는 순간에 정해지는 `recordDate`가 필요해 등록해 두지 않고 부를 때마다 만든다.
    func makeAddTransactionViewModel(recordDate: Date) -> AddTransactionViewModel {
        AddTransactionViewModel(
            recordDate: recordDate,
            addTransactionsUseCase: self.resolve((any AddTransactionsUseCase).self),
            fetchFavoriteTransactionsUseCase: self.resolve((any FetchFavoriteTransactionsUseCase).self),
            fetchRecentTransactionsUseCase: self.resolve((any FetchRecentTransactionsUseCase).self),
            makeSelectCategoryViewModel: self.makeSelectCategoryViewModel(selectedCategory:)
        )
    }

    /// 내역 수정 시트의 상태를 만든다.
    private func makeEditTransactionViewModel(transaction: Transaction) -> EditTransactionViewModel {
        EditTransactionViewModel(
            transaction: transaction,
            updateTransactionUseCase: self.resolve((any UpdateTransactionUseCase).self),
            deleteTransactionUseCase: self.resolve((any DeleteTransactionUseCase).self),
            makeSelectCategoryViewModel: self.makeSelectCategoryViewModel(selectedCategory:)
        )
    }

    /// 내 카테고리 화면의 상태를 만든다. 열 때마다 목록을 새로 받도록 등록해 두지 않고 부를 때마다 만든다.
    func makeCategoryListViewModel() -> CategoryListViewModel {
        CategoryListViewModel(
            fetchTransactionCategoriesUseCase: self.resolve((any FetchTransactionCategoriesUseCase).self),
            makeAddCategoryViewModel: self.makeAddCategoryViewModel(type:),
            makeEditCategoryViewModel: self.makeEditCategoryViewModel(category:)
        )
    }

    /// 카테고리 추가 시트의 상태를 만든다.
    private func makeAddCategoryViewModel(type: TransactionType) -> AddCategoryViewModel {
        AddCategoryViewModel(
            type: type,
            addTransactionCategoryUseCase: self.resolve((any AddTransactionCategoryUseCase).self)
        )
    }

    /// 카테고리 수정 시트의 상태를 만든다.
    private func makeEditCategoryViewModel(category: TransactionCategory) -> EditCategoryViewModel {
        EditCategoryViewModel(
            category: category,
            updateTransactionCategoryUseCase: self.resolve((any UpdateTransactionCategoryUseCase).self),
            deleteTransactionCategoryUseCase: self.resolve((any DeleteTransactionCategoryUseCase).self)
        )
    }

    /// 카테고리 선택 시트의 상태를 만든다. 처음 고르는 거면 `selectedCategory`는 `nil`이다.
    private func makeSelectCategoryViewModel(selectedCategory: TransactionCategory?) -> SelectCategoryViewModel {
        SelectCategoryViewModel(
            selectedCategory: selectedCategory,
            fetchTransactionCategoriesUseCase: self.resolve((any FetchTransactionCategoriesUseCase).self),
            makeAddCategoryViewModel: self.makeAddCategoryViewModel(type:)
        )
    }

    /// 내 즐겨찾기 화면의 상태를 만든다. 열 때마다 목록을 새로 받도록 등록해 두지 않고 부를 때마다 만든다.
    func makeFavoriteListViewModel() -> FavoriteListViewModel {
        FavoriteListViewModel(
            fetchFavoriteTransactionsUseCase: self.resolve((any FetchFavoriteTransactionsUseCase).self),
            makeSelectCategoryViewModel: self.makeSelectCategoryViewModel(selectedCategory:),
            makeAddFavoriteViewModel: self.makeAddFavoriteViewModel(category:),
            makeEditFavoriteViewModel: self.makeEditFavoriteViewModel(favorite:)
        )
    }

    /// 즐겨찾기 추가 시트의 상태를 만든다.
    private func makeAddFavoriteViewModel(category: TransactionCategory) -> AddFavoriteViewModel {
        AddFavoriteViewModel(
            category: category,
            addFavoriteTransactionUseCase: self.resolve((any AddFavoriteTransactionUseCase).self),
            makeSelectCategoryViewModel: self.makeSelectCategoryViewModel(selectedCategory:)
        )
    }

    /// 즐겨찾기 수정 시트의 상태를 만든다.
    private func makeEditFavoriteViewModel(favorite: FavoriteTransaction) -> EditFavoriteViewModel {
        EditFavoriteViewModel(
            favorite: favorite,
            updateFavoriteTransactionUseCase: self.resolve((any UpdateFavoriteTransactionUseCase).self),
            deleteFavoriteTransactionUseCase: self.resolve((any DeleteFavoriteTransactionUseCase).self),
            makeSelectCategoryViewModel: self.makeSelectCategoryViewModel(selectedCategory:)
        )
    }

    func makeComposer(comparison: Bool) -> ShouldIBuyViewModel {
        ShouldIBuyViewModel(
            comparison: comparison,
            fetchMyGroupsUseCase: self.resolve((any FetchMyGroupsUseCase).self),
            createShouldIBuyUseCase: self.resolve((any CreateShouldIBuyUseCase).self),
            fetchPreviewUseCase: self.resolve((any FetchProductPreviewUseCase).self)
        )
    }
}
