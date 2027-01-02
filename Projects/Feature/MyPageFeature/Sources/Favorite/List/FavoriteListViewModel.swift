import Observation

import CategoryFeature
import FeatureUtils
import TransactionDomain

// MARK: - FavoriteListViewModel

/// 내 즐겨찾기 화면의 상태. 즐겨찾기 목록을 들고 지출과 수입으로 나눠 준다.
@MainActor
@Observable
public final class FavoriteListViewModel {

    /// 즐겨찾기를 어디까지 불러왔는지. 지출용과 수입용이 섞여 있다. 아직 조회한 적 없으면 `nil`이다.
    private(set) var loadState: LoadState<[FavoriteTransaction]>?

    /// 즐겨찾기 목록을 가져오는 곳.
    @ObservationIgnored private let fetchFavoriteTransactionsUseCase: any FetchFavoriteTransactionsUseCase

    /// 카테고리 선택 시트의 상태를 만든다. 처음 고르는 거면 `nil`을 넘긴다. 시트를 띄울 때마다 부른다.
    @ObservationIgnored let makeSelectCategoryViewModel: (TransactionCategory?) -> SelectCategoryViewModel

    /// 추가 시트의 상태를 만든다. 선택 시트에서 고른 카테고리를 넘기고, 시트를 띄울 때마다 부른다.
    @ObservationIgnored let makeAddFavoriteViewModel: (TransactionCategory) -> AddFavoriteViewModel

    /// 수정 시트의 상태를 만든다. 시트를 띄울 때마다 부른다.
    @ObservationIgnored let makeEditFavoriteViewModel: (FavoriteTransaction) -> EditFavoriteViewModel

    /// 내 즐겨찾기 화면의 상태를 만든다.
    public init(
        fetchFavoriteTransactionsUseCase: any FetchFavoriteTransactionsUseCase,
        makeSelectCategoryViewModel: @escaping (TransactionCategory?) -> SelectCategoryViewModel,
        makeAddFavoriteViewModel: @escaping (TransactionCategory) -> AddFavoriteViewModel,
        makeEditFavoriteViewModel: @escaping (FavoriteTransaction) -> EditFavoriteViewModel
    ) {
        self.fetchFavoriteTransactionsUseCase = fetchFavoriteTransactionsUseCase
        self.makeSelectCategoryViewModel = makeSelectCategoryViewModel
        self.makeAddFavoriteViewModel = makeAddFavoriteViewModel
        self.makeEditFavoriteViewModel = makeEditFavoriteViewModel
    }
}

// MARK: - 불러오기

extension FavoriteListViewModel {

    /// 즐겨찾기를 아직 못 불러왔고 불러오는 중도 아니면 불러온다. 화면이 나타날 때와 "다시 시도"를 누를 때 뷰가 부른다.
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

    /// 즐겨찾기를 다시 가져온다. 추가, 수정, 삭제가 끝난 뒤 뷰가 부른다. 실패하면 보이던 목록을 그대로 둔다.
    func reload() async {
        do {
            let favorites = try await self.fetchFavoriteTransactionsUseCase.execute()
            self.loadState?.receive(favorites)
        } catch {
            self.loadState?.fail()
        }
    }
}

// MARK: - 목록

extension FavoriteListViewModel {

    /// 저장해 둔 즐겨찾기 전체. 불러오기 전이면 빈 배열이다.
    var favorites: [FavoriteTransaction] {
        self.loadState?.value ?? []
    }

    /// 더 추가할 수 없을 만큼 찼는지.
    var isFull: Bool {
        self.favorites.count >= FavoriteTransaction.maximumCount
    }

    /// 지출과 수입 중 `type`의 즐겨찾기. 없으면 빈 배열이다.
    func favorites(of type: TransactionType) -> [FavoriteTransaction] {
        self.favorites.filter { $0.category.type == type }
    }
}
