import SwiftUI

import CategoryFeature
import DesignSystem
import MyPageFeature
import TransactionDataProvider
import TransactionDomain

/// 마이페이지 기능만 Mock 데이터로 실행하는 데모 앱.
@main
struct MyPageFeatureDemoApp: App {

    /// 데모 전체 토스트 목록.
    @State private var toasts: [ToastItem] = []

    /// 내 카테고리 화면의 상태를 만든다.
    private let makeCategoryListViewModel: () -> CategoryListViewModel

    /// Mock 저장소를 한 벌만 만들어 모든 화면에 같이 넣는다.
    init() {
        let dataSource = MockTransactionDataSource()
        let transactionRepository = PublishingTransactionRepository(dataSource: dataSource)
        let categoryRepository = MockTransactionCategoryRepository(transactionDataSource: dataSource)

        self.makeCategoryListViewModel = {
            CategoryListViewModel(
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
                },
                makeEditCategoryViewModel: { category in
                    EditCategoryViewModel(
                        category: category,
                        updateTransactionCategoryUseCase: UpdateTransactionCategoryUseCaseImpl(
                            categoryRepository: categoryRepository,
                            transactionRepository: transactionRepository
                        ),
                        deleteTransactionCategoryUseCase: DeleteTransactionCategoryUseCaseImpl(
                            categoryRepository: categoryRepository,
                            transactionRepository: transactionRepository
                        )
                    )
                }
            )
        }
    }

    var body: some Scene {
        WindowGroup {
            MyPageView(makeCategoryListViewModel: self.makeCategoryListViewModel)
                .toastStack(self.$toasts)
                .environment(\.showToast, ShowToastAction { [toasts = self.$toasts] message in
                    toasts.wrappedValue.append(ToastItem(message: message))
                })
        }
    }
}
