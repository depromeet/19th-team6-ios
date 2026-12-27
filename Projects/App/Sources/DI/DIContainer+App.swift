import Foundation

import BudgetDataProvider
import BudgetDomain
import GroupDataProvider
import GroupDomain
import GroupHomeFeature
import LedgerFeature
import Network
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
    /// 내역, 카테고리, 목표는 서버에서 가져오고, 그룹, 살까말까, 사용자 프로필은 아직 서버에 연결하지 않아 메모리 샘플을 쓴다.
    private func registerRepositories() {
        let client = APIClient(baseURL: AppServer.baseURL, accessTokenProvider: FixedAccessTokenProvider())
        let transactionRepository = PublishingTransactionRepository(
            dataSource: RemoteTransactionDataSource(client: client)
        )
        let categoryRepository = RemoteTransactionCategoryRepository(client: client)
        let budgetRepository = RemoteBudgetRepository(client: client)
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

        self.register((any AddTransactionsUseCase).self) { container in
            AddTransactionsUseCaseImpl(transactionRepository: container.resolve((any TransactionRepository).self))
        }

        self.register((any FetchTransactionCategoriesUseCase).self) { container in
            FetchTransactionCategoriesUseCaseImpl(
                categoryRepository: container.resolve((any TransactionCategoryRepository).self)
            )
        }

        self.register((any ObserveVotingSummariesUseCase).self) { container in
            ObserveVotingSummariesUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
        }

        self.register((any LoadVotingSummariesUseCase).self) { container in
            LoadVotingSummariesUseCaseImpl(repository: container.resolve((any ShouldIBuyRepository).self))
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
                observeMonthlyTransactionsUseCase: container.resolve((any ObserveMonthlyTransactionsUseCase).self),
                loadMonthlyTransactionsUseCase: container.resolve((any LoadMonthlyTransactionsUseCase).self),
                fetchMonthlyBudgetUseCase: container.resolve((any FetchMonthlyBudgetUseCase).self),
                saveMonthlyBudgetUseCase: container.resolve((any SaveMonthlyBudgetUseCase).self)
            )
        }

        self.register(GroupHomeViewModel.self) { container in
            GroupHomeViewModel(
                observeVotingSummariesUseCase: container.resolve((any ObserveVotingSummariesUseCase).self),
                loadVotingSummariesUseCase: container.resolve((any LoadVotingSummariesUseCase).self),
                fetchUserProfilesUseCase: container.resolve((any FetchUserProfilesUseCase).self),
                voteUseCase: container.resolve((any VoteUseCase).self)
            )
        }
    }
}

// MARK: - 띄울 때 값을 받는 화면

extension DIContainer {

    /// 내역추가 화면의 상태를 만든다. 띄우는 순간에 정해지는 `recordDate`가 필요해 등록해 두지 않고 부를 때마다 만든다.
    func makeAddTransactionViewModel(recordDate: Date) -> AddTransactionViewModel {
        AddTransactionViewModel(
            recordDate: recordDate,
            addTransactionsUseCase: self.resolve((any AddTransactionsUseCase).self),
            fetchTransactionCategoriesUseCase: self.resolve((any FetchTransactionCategoriesUseCase).self)
        )
    }
}
