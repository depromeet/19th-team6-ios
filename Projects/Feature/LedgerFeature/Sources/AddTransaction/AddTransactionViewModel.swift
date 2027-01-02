import Foundation
import Observation

import CategoryFeature
import FeatureUtils
import FoundationExtension
import TransactionDomain

// MARK: - AddTransactionViewModel

/// 내역추가 화면의 상태. 입력 줄 하나와 쌓아 둔 줄들을 들고, 기록하면 쌓아 둔 줄을 화면의 날짜로 한 번에 저장한다.
@MainActor
@Observable
public final class AddTransactionViewModel {

    /// 기록할 날짜(0시). 처음엔 화면을 띄운 쪽이 정하고, 날짜 선택 시트에서 바꾼다.
    private(set) var recordDate: Date

    /// 맨 위에서 입력 중인 줄.
    private(set) var currentDraft = TransactionDraft()

    /// 쌓아 둔 줄. 먼저 추가한 줄이 앞이다.
    private(set) var addedDrafts: [TransactionDraft] = []

    /// 즐겨찾기를 어디까지 불러왔는지. 아직 조회한 적 없으면 `nil`이다.
    private(set) var favoritesState: LoadState<[FavoriteTransaction]>?

    /// 카테고리마다 이전 내역을 어디까지 불러왔는지. 고른 적 없는 카테고리는 키가 없다.
    private var recentTransactionsStates: [TransactionCategory.ID: LoadState<[Transaction]>] = [:]

    /// 저장 중인지. 저장을 두 번 요청하지 못하게 한다. 화면은 저장 중에 입력과 닫기를 막는다.
    private(set) var isRecording = false

    /// 쌓아 둔 줄을 저장하는 곳.
    @ObservationIgnored private let addTransactionsUseCase: any AddTransactionsUseCase

    /// 즐겨찾기를 가져오는 곳.
    @ObservationIgnored private let fetchFavoriteTransactionsUseCase: any FetchFavoriteTransactionsUseCase

    /// 고른 카테고리의 이전 내역을 가져오는 곳.
    @ObservationIgnored private let fetchRecentTransactionsUseCase: any FetchRecentTransactionsUseCase

    /// 카테고리 선택 시트의 상태를 만든다. 이미 고른 카테고리를 받고, 처음 고르는 거면 `nil`을 받는다.
    @ObservationIgnored let makeSelectCategoryViewModel: (TransactionCategory?) -> SelectCategoryViewModel

    /// 내역추가 상태를 만든다. `recordDate`는 처음 기록할 날짜이고, 고를 수 있는 날이어야 한다.
    public init(
        recordDate: Date,
        addTransactionsUseCase: any AddTransactionsUseCase,
        fetchFavoriteTransactionsUseCase: any FetchFavoriteTransactionsUseCase,
        fetchRecentTransactionsUseCase: any FetchRecentTransactionsUseCase,
        makeSelectCategoryViewModel: @escaping (TransactionCategory?) -> SelectCategoryViewModel
    ) {
        self.recordDate = Calendar.gregorian.startOfDay(for: recordDate)
        self.addTransactionsUseCase = addTransactionsUseCase
        self.fetchFavoriteTransactionsUseCase = fetchFavoriteTransactionsUseCase
        self.fetchRecentTransactionsUseCase = fetchRecentTransactionsUseCase
        self.makeSelectCategoryViewModel = makeSelectCategoryViewModel
    }
}

// MARK: - 날짜

extension AddTransactionViewModel {

    /// 기록할 날짜를 `date`(0시)로 바꾼다. 날짜 시트가 고를 수 있는 날만 넘긴다.
    func selectDate(_ date: Date) {
        self.recordDate = date
    }
}

// MARK: - 입력 줄

extension AddTransactionViewModel {

    /// 고른 카테고리를 입력 줄에 넣고, 그 카테고리의 이전 내역을 불러온다. 입력 줄의 단계는 그대로 둔다.
    func selectCategory(_ category: TransactionCategory) async {
        self.currentDraft.category = category
        await self.loadRecentTransactionsIfNeeded()
    }

    /// 내용을 `content`로 바꾼다. 최대 글자 수를 넘으면 받지 않고 이전 내용을 둔다.
    func updateContent(_ content: String) {
        guard content.count <= LedgerPolicy.maximumContentLength else {
            return
        }

        self.currentDraft.content = content
    }

    /// 금액을 `amount`원으로 바꾼다. 금액 칸이 받아들인 값만 넘긴다.
    func updateAmount(_ amount: Int) {
        self.currentDraft.amount = amount
    }

    /// 금액 단계로 넘어간다. 카테고리나 내용이 없으면 그대로 둔다.
    func proceedToAmount() {
        guard self.currentDraft.canProceedToAmount else {
            return
        }

        self.currentDraft.step = .amount
    }

    /// 입력 줄을 쌓고 빈 입력 줄을 연다. 다 채우지 않은 줄은 쌓지 않는다.
    func addDraft() {
        guard self.currentDraft.isComplete else {
            return
        }

        self.addedDrafts.append(self.currentDraft)
        self.currentDraft = TransactionDraft()
    }

    /// 즐겨찾기나 이전 내역의 값으로 한 줄을 쌓고 빈 입력 줄을 연다. 입력 중이던 줄은 버린다.
    func addDraft(category: TransactionCategory, content: String, amount: Int) {
        self.addedDrafts.append(TransactionDraft(category: category, content: content, amount: amount))
        self.currentDraft = TransactionDraft()
    }

    /// 쌓아 둔 줄을 지운다.
    func removeAddedDraft(id: TransactionDraft.ID) {
        self.addedDrafts.removeAll { $0.id == id }
    }
}

// MARK: - 즐겨찾기와 이전 내역

extension AddTransactionViewModel {

    /// 입력 줄에 고른 카테고리의 이전 내역을 어디까지 불러왔는지. 카테고리를 고르기 전이면 `nil`이다.
    var recentTransactionsState: LoadState<[Transaction]>? {
        self.currentDraft.category.flatMap { self.recentTransactionsStates[$0.id] }
    }

    /// 즐겨찾기를 아직 못 불러왔고 불러오는 중도 아니면 불러온다. 화면이 나타날 때와 "다시 시도"를 누를 때 뷰가 부른다.
    func loadFavoritesIfNeeded() async {
        switch self.favoritesState {
        case .loading, .loaded:
            return
        case .failed, nil:
            break
        }

        self.favoritesState = .loading

        do {
            let favorites = try await self.fetchFavoriteTransactionsUseCase.execute()
            self.favoritesState?.receive(favorites)
        } catch {
            self.favoritesState?.fail()
        }
    }

    /// 고른 카테고리의 이전 내역을 아직 못 불러왔고 불러오는 중도 아니면 불러온다. "다시 시도"를 누를 때도 뷰가 부른다.
    func loadRecentTransactionsIfNeeded() async {
        guard let category = self.currentDraft.category else {
            return
        }

        switch self.recentTransactionsStates[category.id] {
        case .loading, .loaded:
            return
        case .failed, nil:
            break
        }

        self.recentTransactionsStates[category.id] = .loading

        do {
            let transactions = try await self.fetchRecentTransactionsUseCase.execute(in: category)
            self.recentTransactionsStates[category.id]?.receive(transactions)
        } catch {
            self.recentTransactionsStates[category.id]?.fail()
        }
    }
}

// MARK: - 기록

extension AddTransactionViewModel {

    /// 입력한 게 하나라도 있는지. 화면이 닫기 전에 확인을 받을지 정할 때 쓴다.
    var hasUnsavedInput: Bool {
        !self.addedDrafts.isEmpty || self.currentDraft.category != nil
    }

    /// 쌓아 둔 줄을 화면의 날짜로 저장한다. 성공하면 쌓아 둔 줄을 비우고 `true`를 돌려준다.
    /// 이미 저장 중이면 아무것도 하지 않고 `false`를 돌려준다. 저장하지 못하면 입력을 그대로 두고 에러를 던진다.
    func record() async throws -> Bool {
        guard !self.isRecording else {
            return false
        }

        self.isRecording = true
        defer { self.isRecording = false }

        let transactions = self.addedDrafts.compactMap { draft in
            draft.category.map {
                TransactionSubmission(
                    category: $0,
                    amount: draft.amount,
                    content: draft.trimmedContent,
                    date: self.recordDate
                )
            }
        }

        try await self.addTransactionsUseCase.execute(transactions)

        // 저장한 줄이 다시 저장되지 않게 비운다.
        self.addedDrafts.removeAll()
        return true
    }
}
