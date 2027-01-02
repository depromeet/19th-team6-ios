import Observation

import CategoryFeature
import TransactionDomain

// MARK: - AddFavoriteViewModel

/// 즐겨찾기 추가 시트의 상태.
@MainActor
@Observable
public final class AddFavoriteViewModel {

    /// 입력 중인 카테고리, 내용, 금액.
    private(set) var draft: FavoriteDraft

    /// 서버에 보내는 중인지. 두 번 보내지 못하게 한다.
    private(set) var isSubmitting = false

    /// 즐겨찾기를 추가하는 곳.
    @ObservationIgnored private let addFavoriteTransactionUseCase: any AddFavoriteTransactionUseCase

    /// 카테고리 변경 시트의 상태를 만든다. 지금 카테고리를 넘기고, 시트를 띄울 때마다 부른다.
    @ObservationIgnored let makeSelectCategoryViewModel: (TransactionCategory?) -> SelectCategoryViewModel

    /// 선택 시트에서 고른 `category`로 시작하는 추가 시트의 상태를 만든다.
    public init(
        category: TransactionCategory,
        addFavoriteTransactionUseCase: any AddFavoriteTransactionUseCase,
        makeSelectCategoryViewModel: @escaping (TransactionCategory?) -> SelectCategoryViewModel
    ) {
        self.draft = FavoriteDraft(category: category, content: "", amount: 0)
        self.addFavoriteTransactionUseCase = addFavoriteTransactionUseCase
        self.makeSelectCategoryViewModel = makeSelectCategoryViewModel
    }

    /// 지금 입력으로 추가할 수 있는지. 다 채우지 않았거나 보내는 중이면 `false`다.
    var canAdd: Bool {
        self.draft.isComplete && !self.isSubmitting
    }

    /// 입력을 `draft`로 바꾼다.
    func updateDraft(_ draft: FavoriteDraft) {
        self.draft = draft
    }

    /// 입력한 즐겨찾기를 추가한다. 성공하면 `true`를 돌려준다.
    /// 추가할 수 없는 상태면 아무것도 하지 않고 `false`를 돌려준다. 실패하면 입력을 두고 에러를 던진다.
    func add() async throws -> Bool {
        guard self.canAdd else {
            return false
        }

        self.isSubmitting = true
        defer { self.isSubmitting = false }

        try await self.addFavoriteTransactionUseCase.execute(FavoriteTransactionSubmission(
            category: self.draft.category,
            amount: self.draft.amount,
            content: self.draft.trimmedContent
        ))
        return true
    }
}
