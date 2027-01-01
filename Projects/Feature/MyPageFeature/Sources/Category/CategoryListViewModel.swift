import Observation

import CategoryFeature
import FeatureUtils
import TransactionDomain

// MARK: - CategoryListViewModel

/// 내 카테고리 화면의 상태. 카테고리 목록을 들고, 지출과 수입 중 보고 있는 쪽을 나눠 준다.
@MainActor
@Observable
public final class CategoryListViewModel {

    /// 카테고리를 어디까지 불러왔는지. 지출용과 수입용이 섞여 있다. 아직 조회한 적 없으면 `nil`이다.
    private(set) var loadState: LoadState<[TransactionCategory]>?

    /// 보고 있는 종류.
    private(set) var selectedType: TransactionType = .expense

    /// 카테고리 목록을 가져오는 곳.
    @ObservationIgnored private let fetchTransactionCategoriesUseCase: any FetchTransactionCategoriesUseCase

    /// 추가 시트의 상태를 만든다. 시트를 띄울 때마다 부른다.
    @ObservationIgnored let makeAddCategoryViewModel: (TransactionType) -> AddCategoryViewModel

    /// 수정 시트의 상태를 만든다. 시트를 띄울 때마다 부른다.
    @ObservationIgnored let makeEditCategoryViewModel: (TransactionCategory) -> EditCategoryViewModel

    /// 내 카테고리 화면의 상태를 만든다.
    public init(
        fetchTransactionCategoriesUseCase: any FetchTransactionCategoriesUseCase,
        makeAddCategoryViewModel: @escaping (TransactionType) -> AddCategoryViewModel,
        makeEditCategoryViewModel: @escaping (TransactionCategory) -> EditCategoryViewModel
    ) {
        self.fetchTransactionCategoriesUseCase = fetchTransactionCategoriesUseCase
        self.makeAddCategoryViewModel = makeAddCategoryViewModel
        self.makeEditCategoryViewModel = makeEditCategoryViewModel
    }
}

// MARK: - 불러오기

extension CategoryListViewModel {

    /// 카테고리를 아직 못 불러왔고 불러오는 중도 아니면 불러온다. 화면이 나타날 때와 "다시 시도"를 누를 때 뷰가 부른다.
    func loadIfNeeded() async {
        switch self.loadState {
        case .loading, .loaded:
            return
        case .failed, nil:
            break
        }

        self.loadState = .loading
        await self.reload()
    }

    /// 카테고리를 다시 가져온다. 추가, 수정, 삭제가 끝난 뒤 뷰가 부른다. 실패하면 보이던 목록을 그대로 둔다.
    func reload() async {
        do {
            let categories = try await self.fetchTransactionCategoriesUseCase.execute()
            self.loadState?.receive(categories)
        } catch {
            self.loadState?.fail()
        }
    }
}

// MARK: - 목록

extension CategoryListViewModel {

    /// 보고 있는 종류에서 사용자가 추가한 카테고리. 없으면 빈 배열이다.
    var customCategories: [TransactionCategory] {
        self.visibleCategories.filter { !$0.isDefault }
    }

    /// 보고 있는 종류의 기본 카테고리.
    var defaultCategories: [TransactionCategory] {
        self.visibleCategories.filter(\.isDefault)
    }

    /// 보고 있는 종류의 카테고리 전체. 불러오기 전이면 빈 배열이다.
    private var visibleCategories: [TransactionCategory] {
        (self.loadState?.value ?? []).filter { $0.type == self.selectedType }
    }

    /// 지출과 수입 중 `type`을 보여 준다.
    func selectType(_ type: TransactionType) {
        self.selectedType = type
    }
}
