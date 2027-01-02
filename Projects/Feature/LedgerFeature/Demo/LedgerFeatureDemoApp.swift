import SwiftUI

import BudgetDataProvider
import BudgetDomain
import CategoryFeature
import DesignSystem
import LedgerFeature
import TransactionDataProvider
import TransactionDomain

/// 가계부 기능만 Mock 데이터로 실행하는 데모 앱.
@main
struct LedgerFeatureDemoApp: App {

    /// 홈 상태.
    @State private var homeViewModel: LedgerHomeViewModel

    /// 내역추가 화면을 열 때 넘기는 기록할 날짜. 열지 않았으면 `nil`이다.
    @State private var addTransactionDate: Date?

    /// 데모 전체 토스트 목록.
    @State private var toasts: [ToastItem] = []

    /// 기록할 날짜를 받아 내역추가 화면의 상태를 만든다.
    private let makeAddTransactionViewModel: (Date) -> AddTransactionViewModel

    /// Mock 저장소를 한 벌만 만들어 모든 화면에 같이 넣는다.
    init() {
        let dataSource = MockTransactionDataSource()
        let transactionRepository = PublishingTransactionRepository(dataSource: dataSource)
        let categoryRepository = MockTransactionCategoryRepository(transactionDataSource: dataSource)
        let favoriteRepository = MockFavoriteTransactionRepository()
        let budgetRepository = MockBudgetRepository()

        let makeSelectCategoryViewModel: (TransactionCategory?) -> SelectCategoryViewModel = { selectedCategory in
            SelectCategoryViewModel(
                selectedCategory: selectedCategory,
                fetchTransactionCategoriesUseCase: FetchTransactionCategoriesUseCaseImpl(
                    categoryRepository: categoryRepository
                ),
                makeAddCategoryViewModel: { type in
                    AddCategoryViewModel(
                        type: type,
                        addTransactionCategoryUseCase: AddTransactionCategoryUseCaseImpl(
                            categoryRepository: categoryRepository
                        )
                    )
                }
            )
        }

        self._homeViewModel = State(initialValue: LedgerHomeViewModel(
            observeMonthlyTransactionsUseCase: ObserveMonthlyTransactionsUseCaseImpl(
                transactionRepository: transactionRepository
            ),
            loadMonthlyTransactionsUseCase: LoadMonthlyTransactionsUseCaseImpl(
                transactionRepository: transactionRepository
            ),
            fetchMonthlyBudgetUseCase: FetchMonthlyBudgetUseCaseImpl(budgetRepository: budgetRepository),
            saveMonthlyBudgetUseCase: SaveMonthlyBudgetUseCaseImpl(budgetRepository: budgetRepository),
            makeEditTransactionViewModel: { transaction in
                EditTransactionViewModel(
                    transaction: transaction,
                    updateTransactionUseCase: UpdateTransactionUseCaseImpl(
                        transactionRepository: transactionRepository
                    ),
                    deleteTransactionUseCase: DeleteTransactionUseCaseImpl(
                        transactionRepository: transactionRepository
                    ),
                    makeSelectCategoryViewModel: makeSelectCategoryViewModel
                )
            }
        ))

        self.makeAddTransactionViewModel = { recordDate in
            AddTransactionViewModel(
                recordDate: recordDate,
                addTransactionsUseCase: AddTransactionsUseCaseImpl(transactionRepository: transactionRepository),
                fetchFavoriteTransactionsUseCase: FetchFavoriteTransactionsUseCaseImpl(
                    favoriteRepository: favoriteRepository
                ),
                fetchRecentTransactionsUseCase: FetchRecentTransactionsUseCaseImpl(
                    transactionRepository: transactionRepository
                ),
                makeSelectCategoryViewModel: makeSelectCategoryViewModel
            )
        }
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                LedgerHomeView(viewModel: self.homeViewModel)
                    .overlay(alignment: .bottomTrailing) {
                        // 앱에서는 탭 화면의 `+` 메뉴가 띄운다.
                        GlassAddButton(accessibilityLabel: "내역 추가", tint: .brand600) {
                            self.addTransactionDate = self.homeViewModel.selectedDate
                        }
                        .padding([.bottom, .trailing], .s16)
                    }
                    .navigationDestination(item: self.$addTransactionDate) { date in
                        AddTransactionView(viewModel: self.makeAddTransactionViewModel(date)) { recordDate in
                            Task { await self.homeViewModel.selectDate(recordDate) }
                        }
                    }
            }
            .toastStack(self.$toasts)
            .environment(\.showToast, ShowToastAction { [toasts = self.$toasts] message in
                toasts.wrappedValue.append(ToastItem(message: message))
            })
        }
    }
}
