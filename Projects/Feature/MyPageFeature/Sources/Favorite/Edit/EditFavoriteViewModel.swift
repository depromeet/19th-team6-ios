import Observation

import CategoryFeature
import TransactionDomain

// MARK: - EditFavoriteViewModel

/// 즐겨찾기 수정 시트의 상태. 저장해 둔 즐겨찾기를 고치거나 지운다.
@MainActor
@Observable
public final class EditFavoriteViewModel {

    /// 입력 중인 카테고리, 내용, 금액. 지금 값으로 채운 채 시작한다.
    private(set) var draft: FavoriteDraft

    /// 서버에 보내는 중인지. 두 번 보내지 못하게 한다.
    private(set) var isSubmitting = false

    /// 고치거나 지울 즐겨찾기의 ID.
    @ObservationIgnored private let favoriteID: FavoriteTransaction.ID

    /// 즐겨찾기를 고치는 곳.
    @ObservationIgnored private let updateFavoriteTransactionUseCase: any UpdateFavoriteTransactionUseCase

    /// 즐겨찾기를 지우는 곳.
    @ObservationIgnored private let deleteFavoriteTransactionUseCase: any DeleteFavoriteTransactionUseCase

    /// 카테고리 변경 시트의 상태를 만든다. 지금 카테고리를 넘기고, 시트를 띄울 때마다 부른다.
    @ObservationIgnored let makeSelectCategoryViewModel: (TransactionCategory?) -> SelectCategoryViewModel

    /// `favorite`을 수정하는 시트의 상태를 만든다.
    public init(
        favorite: FavoriteTransaction,
        updateFavoriteTransactionUseCase: any UpdateFavoriteTransactionUseCase,
        deleteFavoriteTransactionUseCase: any DeleteFavoriteTransactionUseCase,
        makeSelectCategoryViewModel: @escaping (TransactionCategory?) -> SelectCategoryViewModel
    ) {
        self.favoriteID = favorite.id
        self.draft = FavoriteDraft(category: favorite.category, content: favorite.content, amount: favorite.amount)
        self.updateFavoriteTransactionUseCase = updateFavoriteTransactionUseCase
        self.deleteFavoriteTransactionUseCase = deleteFavoriteTransactionUseCase
        self.makeSelectCategoryViewModel = makeSelectCategoryViewModel
    }

    /// 지금 입력으로 저장할 수 있는지. 다 채우지 않았거나 보내는 중이면 `false`다.
    var canSave: Bool {
        self.draft.isComplete && !self.isSubmitting
    }

    /// 입력을 `draft`로 바꾼다.
    func updateDraft(_ draft: FavoriteDraft) {
        self.draft = draft
    }

    /// 입력한 값으로 즐겨찾기를 고친다. 성공하면 `true`를 돌려준다.
    /// 저장할 수 없는 상태면 아무것도 하지 않고 `false`를 돌려준다. 실패하면 입력을 두고 에러를 던진다.
    func save() async throws -> Bool {
        guard self.canSave else {
            return false
        }

        self.isSubmitting = true
        defer { self.isSubmitting = false }

        try await self.updateFavoriteTransactionUseCase.execute(FavoriteTransaction(
            id: self.favoriteID,
            category: self.draft.category,
            amount: self.draft.amount,
            content: self.draft.trimmedContent
        ))
        return true
    }

    /// 즐겨찾기를 지운다. 성공하면 `true`를 돌려준다.
    /// 이미 보내는 중이면 아무것도 하지 않고 `false`를 돌려준다. 실패하면 에러를 던진다.
    func delete() async throws -> Bool {
        guard !self.isSubmitting else {
            return false
        }

        self.isSubmitting = true
        defer { self.isSubmitting = false }

        try await self.deleteFavoriteTransactionUseCase.execute(id: self.favoriteID)
        return true
    }
}
