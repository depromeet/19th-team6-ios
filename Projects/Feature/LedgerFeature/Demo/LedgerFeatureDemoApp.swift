import SwiftUI

import BudgetDataProvider
import BudgetDomain
import LedgerFeature
import TransactionDataProvider
import TransactionDomain

/// 가계부 기능만 Mock 데이터로 실행하는 데모 앱.
@main
struct LedgerFeatureDemoApp: App {

    /// Mock 저장소를 한 벌만 만들어 모든 화면에 같이 넣은 홈 상태.
    @State private var homeViewModel: LedgerHomeViewModel = {
        let transactionRepository = MockTransactionRepository()
        let categoryRepository = MockTransactionCategoryRepository(transactionRepository: transactionRepository)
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

    var body: some Scene {
        WindowGroup {
            LedgerHomeView(viewModel: self.homeViewModel)
        }
    }
}
