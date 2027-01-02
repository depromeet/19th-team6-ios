import Observation

import CategoryFeature
import TransactionDomain

// MARK: - EditTransactionViewModel

/// 내역 수정 시트의 상태. 저장해 둔 내역을 고치거나 지운다. 홈은 내역을 구독하고 있어서 결과를 따로 넘기지 않는다.
@MainActor
@Observable
public final class EditTransactionViewModel {

    /// 고치는 중인 값. 지금 값으로 채운 채 시작한다.
    private(set) var draft: EditTransactionDraft

    /// 서버에 보내는 중인지. 두 번 보내지 못하게 한다.
    private(set) var isSubmitting = false

    /// 고치거나 지울 내역의 ID.
    @ObservationIgnored private let transactionID: Transaction.ID

    /// 내역을 고치는 곳.
    @ObservationIgnored private let updateTransactionUseCase: any UpdateTransactionUseCase

    /// 내역을 지우는 곳.
    @ObservationIgnored private let deleteTransactionUseCase: any DeleteTransactionUseCase

    /// 카테고리 선택 시트의 상태를 만든다. 지금 카테고리를 넘기고, 시트를 띄울 때마다 부른다.
    @ObservationIgnored let makeSelectCategoryViewModel: (TransactionCategory?) -> SelectCategoryViewModel

    /// `transaction`을 수정하는 시트의 상태를 만든다.
    public init(
        transaction: Transaction,
        updateTransactionUseCase: any UpdateTransactionUseCase,
        deleteTransactionUseCase: any DeleteTransactionUseCase,
        makeSelectCategoryViewModel: @escaping (TransactionCategory?) -> SelectCategoryViewModel
    ) {
        self.transactionID = transaction.id
        self.draft = EditTransactionDraft(
            category: transaction.category,
            content: transaction.content,
            amount: transaction.amount,
            date: transaction.date
        )
        self.updateTransactionUseCase = updateTransactionUseCase
        self.deleteTransactionUseCase = deleteTransactionUseCase
        self.makeSelectCategoryViewModel = makeSelectCategoryViewModel
    }

    /// 지금 입력으로 저장할 수 있는지. 다 채우지 않았거나 보내는 중이면 `false`다.
    var canSave: Bool {
        self.draft.isComplete && !self.isSubmitting
    }

    /// 입력을 `draft`로 바꾼다.
    func updateDraft(_ draft: EditTransactionDraft) {
        self.draft = draft
    }

    /// 입력한 값으로 내역을 고친다. 성공하면 `true`를 돌려준다.
    /// 저장할 수 없는 상태면 아무것도 하지 않고 `false`를 돌려준다. 실패하면 입력을 두고 에러를 던진다.
    func save() async throws -> Bool {
        guard self.canSave else {
            return false
        }

        self.isSubmitting = true
        defer { self.isSubmitting = false }

        try await self.updateTransactionUseCase.execute(Transaction(
            id: self.transactionID,
            category: self.draft.category,
            amount: self.draft.amount,
            content: self.draft.trimmedContent,
            date: self.draft.date
        ))
        return true
    }

    /// 내역을 지운다. 성공하면 `true`를 돌려준다.
    /// 이미 보내는 중이면 아무것도 하지 않고 `false`를 돌려준다. 실패하면 에러를 던진다.
    func delete() async throws -> Bool {
        guard !self.isSubmitting else {
            return false
        }

        self.isSubmitting = true
        defer { self.isSubmitting = false }

        try await self.deleteTransactionUseCase.execute(id: self.transactionID)
        return true
    }
}
