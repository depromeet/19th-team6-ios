import Observation

import FeatureUtils
import TransactionDomain

// MARK: - SelectCategoryViewModel

/// 카테고리 선택 시트의 상태. 고른 카테고리는 버튼을 누르기 전까지 시트 안에서만 바뀐다.
@MainActor
@Observable
public final class SelectCategoryViewModel {

    /// 이미 고른 카테고리를 바꾸는 중인지. 처음 고르는 거면 `false`다. 제목과 버튼 문구가 이 값을 따른다.
    let isChanging: Bool

    /// 카테고리를 어디까지 불러왔는지. 지출용과 수입용이 섞여 있다. 아직 조회한 적 없으면 `nil`이다.
    private(set) var loadState: LoadState<[TransactionCategory]>?

    /// 보고 있는 종류.
    private(set) var selectedType: TransactionType

    /// 마지막으로 고른 카테고리. 보고 있는 종류와 다를 수 있다.
    private var selection: TransactionCategory?

    /// 카테고리 목록을 가져오는 곳.
    @ObservationIgnored private let fetchTransactionCategoriesUseCase: any FetchTransactionCategoriesUseCase

    /// 추가 시트의 상태를 만든다. 시트를 띄울 때마다 부른다.
    @ObservationIgnored let makeAddCategoryViewModel: (TransactionType) -> AddCategoryViewModel

    /// 선택 시트의 상태를 만든다.
    /// - Parameter selectedCategory: 이미 고른 카테고리. 처음 고르는 거면 `nil`이고, 지출부터 보인다.
    public init(
        selectedCategory: TransactionCategory?,
        fetchTransactionCategoriesUseCase: any FetchTransactionCategoriesUseCase,
        makeAddCategoryViewModel: @escaping (TransactionType) -> AddCategoryViewModel
    ) {
        self.isChanging = selectedCategory != nil
        self.selection = selectedCategory
        self.selectedType = selectedCategory?.type ?? .expense
        self.fetchTransactionCategoriesUseCase = fetchTransactionCategoriesUseCase
        self.makeAddCategoryViewModel = makeAddCategoryViewModel
    }
}

// MARK: - 불러오기

extension SelectCategoryViewModel {

    /// 카테고리를 아직 못 불러왔고 불러오는 중도 아니면 불러온다. 시트가 나타날 때와 "다시 시도"를 누를 때 뷰가 부른다.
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

    /// 카테고리를 다시 가져온다. 카테고리를 추가한 뒤 뷰가 부른다. 실패하면 보이던 목록을 그대로 둔다.
    func reload() async {
        do {
            let categories = try await self.fetchTransactionCategoriesUseCase.execute()
            self.loadState?.receive(categories)
        } catch {
            self.loadState?.fail()
        }
    }
}

// MARK: - 고르기

extension SelectCategoryViewModel {

    /// 보고 있는 종류에서 고른 카테고리. 다른 종류로 바꾸면 `nil`이고, 되돌아오면 고른 것이 다시 나온다.
    var selectedCategory: TransactionCategory? {
        self.selection?.type == self.selectedType ? self.selection : nil
    }

    /// 보고 있는 종류의 카테고리. 불러오기 전이면 빈 배열이다.
    var visibleCategories: [TransactionCategory] {
        self.categories(of: self.selectedType)
    }

    /// 지출과 수입 중 더 많은 쪽의 카테고리 수. 종류를 바꿔도 시트 높이가 그대로이게 하는 데 쓴다.
    var maximumCategoryCount: Int {
        max(self.categories(of: .expense).count, self.categories(of: .income).count)
    }

    /// 지출과 수입 중 `type`을 보여 준다.
    func selectType(_ type: TransactionType) {
        self.selectedType = type
    }

    /// `category`를 고른다.
    func selectCategory(_ category: TransactionCategory) {
        self.selection = category
    }

    /// `type`의 카테고리. 서버는 추가한 카테고리를 기타 앞에 주지만, 기본 카테고리를 기타까지 먼저 놓고 그 뒤에 둔다.
    private func categories(of type: TransactionType) -> [TransactionCategory] {
        let categories = (self.loadState?.value ?? []).filter { $0.type == type }
        return categories.filter(\.isDefault) + categories.filter { !$0.isDefault }
    }
}
