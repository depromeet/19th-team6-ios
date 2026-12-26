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
        let transactionRepository = PublishingTransactionRepository(dataSource: MockTransactionDataSource())
        let budgetRepository = MockBudgetRepository(transactionRepository: transactionRepository)

        return LedgerHomeViewModel(
            fetchDailyAchievementsUseCase: FetchDailyAchievementsUseCaseImpl(budgetRepository: budgetRepository),
            observeMonthlyTransactionsUseCase: ObserveMonthlyTransactionsUseCaseImpl(
                transactionRepository: transactionRepository
            ),
            loadMonthlyTransactionsUseCase: LoadMonthlyTransactionsUseCaseImpl(
                transactionRepository: transactionRepository
            )
        )
    }()

    var body: some Scene {
        WindowGroup {
            LedgerHomeView(viewModel: self.homeViewModel)
        }
    }
}
