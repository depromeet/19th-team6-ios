import SwiftUI

import BudgetData
import BudgetDomain
import LedgerFeature
import TransactionData
import TransactionDomain

/// 앱의 루트 화면. 기능 화면을 조립하고, 필요한 구현을 만들어 넣어 준다.
struct ContentView: View {

    /// Mock 저장소를 한 벌만 만들어 넣은 가계부 홈 상태. 다른 가계부 화면이 생기면 같은 저장소를 넣는다.
    @State private var ledgerHomeViewModel: LedgerHomeViewModel = {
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
            )
        )
    }()

    var body: some View {
        LedgerHomeView(viewModel: self.ledgerHomeViewModel)
    }
}

#Preview {
    ContentView()
}
