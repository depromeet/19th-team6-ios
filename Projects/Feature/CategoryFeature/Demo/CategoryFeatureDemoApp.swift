import SwiftUI

import CategoryFeature
import DesignSystem
import TransactionDataProvider
import TransactionDomain

/// 카테고리 시트만 Mock 데이터로 실행하는 데모 앱.
@main
struct CategoryFeatureDemoApp: App {

    /// 선택 시트를 띄웠는지.
    @State private var isSelecting = false

    /// 선택 시트에서 고른 카테고리. 아직 고르지 않았으면 `nil`이다.
    @State private var selectedCategory: TransactionCategory?

    /// 지출 추가 시트를 띄웠는지.
    @State private var isAddingExpense = false

    /// 수입 추가 시트를 띄웠는지.
    @State private var isAddingIncome = false

    /// 수정 시트를 띄운 카테고리. 시트가 없으면 `nil`이다.
    @State private var editingCategory: TransactionCategory?

    /// 지금 저장돼 있는 카테고리.
    @State private var categories: [TransactionCategory] = []

    /// 데모 전체 토스트 목록.
    @State private var toasts: [ToastItem] = []

    /// 카테고리를 들고 있는 곳.
    private let categoryRepository: MockTransactionCategoryRepository

    /// 내역을 들고 있는 곳.
    private let transactionRepository: PublishingTransactionRepository

    /// Mock 저장소를 한 벌만 만든다.
    init() {
        let dataSource = MockTransactionDataSource()
        self.categoryRepository = MockTransactionCategoryRepository(transactionDataSource: dataSource)
        self.transactionRepository = PublishingTransactionRepository(dataSource: dataSource)
    }

    var body: some Scene {
        WindowGroup {
            List {
                Section("선택 시트") {
                    Button(self.selectedCategory?.name ?? "카테고리 선택") { self.isSelecting = true }
                }

                Section("추가 시트") {
                    Button("지출 카테고리 추가") { self.isAddingExpense = true }
                    Button("수입 카테고리 추가") { self.isAddingIncome = true }
                }

                Section("추가한 카테고리를 누르면 수정 시트") {
                    ForEach(self.categories.filter { !$0.isDefault }) { category in
                        Button(category.name) { self.editingCategory = category }
                    }
                }
            }
            .task { await self.load() }
            .sheet(isPresented: self.$isSelecting) {
                SelectCategorySheet(viewModel: self.makeSelectViewModel()) { category in
                    self.selectedCategory = category
                    self.isSelecting = false
                }
            }
            .sheet(isPresented: self.$isAddingExpense) {
                AddCategorySheet(viewModel: self.makeAddViewModel(type: .expense)) {
                    Task { await self.load() }
                }
            }
            .sheet(isPresented: self.$isAddingIncome) {
                AddCategorySheet(viewModel: self.makeAddViewModel(type: .income)) {
                    Task { await self.load() }
                }
            }
            .sheet(item: self.$editingCategory) { category in
                EditCategorySheet(viewModel: self.makeEditViewModel(category: category)) {
                    Task { await self.load() }
                }
            }
            .toastStack(self.$toasts)
            .environment(\.showToast, ShowToastAction { [toasts = self.$toasts] message in
                toasts.wrappedValue.append(ToastItem(message: message))
            })
        }
    }

    /// 카테고리를 다시 가져온다.
    private func load() async {
        self.categories = await (try? self.categoryRepository.fetchCategories()) ?? []
    }

    /// 선택 시트의 상태를 만든다.
    private func makeSelectViewModel() -> SelectCategoryViewModel {
        SelectCategoryViewModel(
            selectedCategory: self.selectedCategory,
            fetchTransactionCategoriesUseCase: FetchTransactionCategoriesUseCaseImpl(
                categoryRepository: self.categoryRepository
            ),
            makeAddCategoryViewModel: self.makeAddViewModel(type:)
        )
    }

    /// 추가 시트의 상태를 만든다.
    private func makeAddViewModel(type: TransactionType) -> AddCategoryViewModel {
        AddCategoryViewModel(
            type: type,
            addTransactionCategoryUseCase: AddTransactionCategoryUseCaseImpl(
                categoryRepository: self.categoryRepository
            )
        )
    }

    /// 수정 시트의 상태를 만든다.
    private func makeEditViewModel(category: TransactionCategory) -> EditCategoryViewModel {
        EditCategoryViewModel(
            category: category,
            updateTransactionCategoryUseCase: UpdateTransactionCategoryUseCaseImpl(
                categoryRepository: self.categoryRepository,
                transactionRepository: self.transactionRepository
            ),
            deleteTransactionCategoryUseCase: DeleteTransactionCategoryUseCaseImpl(
                categoryRepository: self.categoryRepository,
                transactionRepository: self.transactionRepository
            )
        )
    }
}
