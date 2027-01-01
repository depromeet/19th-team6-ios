import Observation

import TransactionDomain

// MARK: - EditCategoryViewModel

/// 카테고리 수정 시트의 상태. 사용자가 추가했던 카테고리를 고치거나 지운다.
@MainActor
@Observable
public final class EditCategoryViewModel {

    /// 수정하기 전의 카테고리.
    let category: TransactionCategory

    /// 입력 중인 이름과 아이콘. 지금 값으로 채운 채 시작한다.
    private(set) var draft: CategoryDraft

    /// 서버에 보내는 중인지. 두 번 보내지 못하게 한다.
    private(set) var isSubmitting = false

    /// 카테고리를 고치는 곳.
    @ObservationIgnored private let updateTransactionCategoryUseCase: any UpdateTransactionCategoryUseCase

    /// 카테고리를 지우는 곳.
    @ObservationIgnored private let deleteTransactionCategoryUseCase: any DeleteTransactionCategoryUseCase

    /// `category`를 수정하는 시트의 상태를 만든다.
    public init(
        category: TransactionCategory,
        updateTransactionCategoryUseCase: any UpdateTransactionCategoryUseCase,
        deleteTransactionCategoryUseCase: any DeleteTransactionCategoryUseCase
    ) {
        self.category = category
        self.draft = CategoryDraft(name: category.name, iconKey: category.iconKey)
        self.updateTransactionCategoryUseCase = updateTransactionCategoryUseCase
        self.deleteTransactionCategoryUseCase = deleteTransactionCategoryUseCase
    }

    /// 지금 입력으로 저장할 수 있는지. 다 채우지 않았거나 보내는 중이면 `false`다.
    var canSave: Bool {
        self.draft.isComplete && !self.isSubmitting
    }

    /// 입력을 `draft`로 바꾼다.
    func updateDraft(_ draft: CategoryDraft) {
        self.draft = draft
    }

    /// 입력한 이름과 아이콘으로 카테고리를 고친다. 성공하면 `true`를 돌려준다.
    /// 저장할 수 없는 상태면 아무것도 하지 않고 `false`를 돌려준다. 실패하면 입력을 두고 에러를 던진다.
    func save() async throws -> Bool {
        guard self.canSave else {
            return false
        }

        self.isSubmitting = true
        defer { self.isSubmitting = false }

        try await self.updateTransactionCategoryUseCase.execute(TransactionCategory(
            id: self.category.id,
            name: self.draft.trimmedName,
            iconKey: self.draft.iconKey,
            type: self.category.type,
            isDefault: self.category.isDefault
        ))
        return true
    }

    /// 카테고리를 지운다. 성공하면 `true`를 돌려준다.
    /// 이미 보내는 중이면 아무것도 하지 않고 `false`를 돌려준다. 실패하면 에러를 던진다.
    func delete() async throws -> Bool {
        guard !self.isSubmitting else {
            return false
        }

        self.isSubmitting = true
        defer { self.isSubmitting = false }

        try await self.deleteTransactionCategoryUseCase.execute(id: self.category.id)
        return true
    }
}
