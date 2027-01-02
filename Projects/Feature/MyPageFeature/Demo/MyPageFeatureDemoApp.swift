import SwiftUI

import CategoryFeature
import DesignSystem
import MyPageFeature
import TransactionDataProvider
import TransactionDomain
import UserDataProvider
import UserDomain

/// 마이페이지 기능만 Mock 데이터로 실행하는 데모 앱.
@main
struct MyPageFeatureDemoApp: App {

    /// 데모 전체 토스트 목록.
    @State private var toasts: [ToastItem] = []

    /// 마이 홈의 상태.
    @State private var viewModel = MyPageViewModel(
        fetchMyProfileUseCase: FetchMyProfileUseCaseImpl(repository: MockMyProfileRepository()),
        logOutUseCase: LogOutUseCaseImpl(repository: MockLoginRepository())
    )

    /// 내 카테고리 화면의 상태를 만든다.
    private let makeCategoryListViewModel: () -> CategoryListViewModel

    /// 내 즐겨찾기 화면의 상태를 만든다.
    private let makeFavoriteListViewModel: () -> FavoriteListViewModel

    /// Mock 저장소를 한 벌만 만들어 모든 화면에 같이 넣는다.
    init() {
        let dataSource = MockTransactionDataSource()
        let transactionRepository = PublishingTransactionRepository(dataSource: dataSource)
        let categoryRepository = MockTransactionCategoryRepository(transactionDataSource: dataSource)
        let favoriteRepository = MockFavoriteTransactionRepository()

        let fetchCategoriesUseCase = FetchTransactionCategoriesUseCaseImpl(categoryRepository: categoryRepository)

        let makeAddCategoryViewModel: (TransactionType) -> AddCategoryViewModel = { type in
            AddCategoryViewModel(
                type: type,
                addTransactionCategoryUseCase: AddTransactionCategoryUseCaseImpl(
                    categoryRepository: categoryRepository
                )
            )
        }

        let makeSelectCategoryViewModel: (TransactionCategory?) -> SelectCategoryViewModel = { selectedCategory in
            SelectCategoryViewModel(
                selectedCategory: selectedCategory,
                fetchTransactionCategoriesUseCase: fetchCategoriesUseCase,
                makeAddCategoryViewModel: makeAddCategoryViewModel
            )
        }

        self.makeCategoryListViewModel = {
            CategoryListViewModel(
                fetchTransactionCategoriesUseCase: fetchCategoriesUseCase,
                makeAddCategoryViewModel: makeAddCategoryViewModel,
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

        self.makeFavoriteListViewModel = {
            FavoriteListViewModel(
                fetchFavoriteTransactionsUseCase: FetchFavoriteTransactionsUseCaseImpl(
                    favoriteRepository: favoriteRepository
                ),
                makeSelectCategoryViewModel: makeSelectCategoryViewModel,
                makeAddFavoriteViewModel: { category in
                    AddFavoriteViewModel(
                        category: category,
                        addFavoriteTransactionUseCase: AddFavoriteTransactionUseCaseImpl(
                            favoriteRepository: favoriteRepository
                        ),
                        makeSelectCategoryViewModel: makeSelectCategoryViewModel
                    )
                },
                makeEditFavoriteViewModel: { favorite in
                    EditFavoriteViewModel(
                        favorite: favorite,
                        updateFavoriteTransactionUseCase: UpdateFavoriteTransactionUseCaseImpl(
                            favoriteRepository: favoriteRepository
                        ),
                        deleteFavoriteTransactionUseCase: DeleteFavoriteTransactionUseCaseImpl(
                            favoriteRepository: favoriteRepository
                        ),
                        makeSelectCategoryViewModel: makeSelectCategoryViewModel
                    )
                }
            )
        }
    }

    var body: some Scene {
        WindowGroup {
            MyPageView(
                viewModel: self.viewModel,
                makeCategoryListViewModel: self.makeCategoryListViewModel,
                makeFavoriteListViewModel: self.makeFavoriteListViewModel,
                onLogOut: { self.toasts.append(ToastItem(message: "로그아웃했어요")) }
            )
            .toastStack(self.$toasts)
            .environment(\.showToast, ShowToastAction { [toasts = self.$toasts] message in
                toasts.wrappedValue.append(ToastItem(message: message))
            })
        }
    }
}
