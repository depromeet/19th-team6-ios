import Observation

import DesignSystem
import TransactionDomain

// MARK: - AddCategoryViewModel

/// 카테고리 추가 시트의 상태.
@MainActor
@Observable
public final class AddCategoryViewModel {

    /// 지출용과 수입용 중 무엇을 추가하는지. 시트에서 바꿀 수 없다.
    let type: TransactionType

    /// 입력 중인 이름과 아이콘.
    private(set) var draft = CategoryDraft(name: "", iconKey: CategoryIcon.selectable[0].iconKey)

    /// 서버에 보내는 중인지. 두 번 보내지 못하게 한다.
    private(set) var isSubmitting = false

    /// 카테고리를 추가하는 곳.
    @ObservationIgnored private let addTransactionCategoryUseCase: any AddTransactionCategoryUseCase

    /// `type` 카테고리를 추가하는 시트의 상태를 만든다.
    public init(type: TransactionType, addTransactionCategoryUseCase: any AddTransactionCategoryUseCase) {
        self.type = type
        self.addTransactionCategoryUseCase = addTransactionCategoryUseCase
    }

    /// 지금 입력으로 추가할 수 있는지. 다 채우지 않았거나 보내는 중이면 `false`다.
    var canAdd: Bool {
        self.draft.isComplete && !self.isSubmitting
    }

    /// 입력을 `draft`로 바꾼다.
    func updateDraft(_ draft: CategoryDraft) {
        self.draft = draft
    }

    /// 입력한 카테고리를 추가한다. 성공하면 `true`를 돌려준다.
    /// 추가할 수 없는 상태면 아무것도 하지 않고 `false`를 돌려준다. 실패하면 입력을 두고 에러를 던진다.
    func add() async throws -> Bool {
        guard self.canAdd else {
            return false
        }

        self.isSubmitting = true
        defer { self.isSubmitting = false }

        try await self.addTransactionCategoryUseCase.execute(
            TransactionCategorySubmission(name: self.draft.trimmedName, iconKey: self.draft.iconKey, type: self.type)
        )
        return true
    }
}
