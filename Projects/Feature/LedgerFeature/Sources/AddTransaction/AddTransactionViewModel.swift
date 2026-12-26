import Foundation
import Observation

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

    /// 고를 수 있는 카테고리를 어디까지 불러왔는지. 아직 조회한 적 없으면 `nil`이다.
    private(set) var categoriesLoadState: LoadState<[TransactionCategory]>?

    /// 맨 위에서 입력 중인 줄.
    private(set) var currentDraft = TransactionDraft()

    /// 쌓아 둔 줄. 먼저 추가한 줄이 앞이다.
    private(set) var addedDrafts: [TransactionDraft] = []

    /// 저장 중인지. 저장을 두 번 요청하지 못하게 한다. 화면은 저장 중에 닫기 버튼을 막는다.
    private(set) var isRecording = false

    /// 쌓아 둔 줄을 저장하는 곳.
    @ObservationIgnored private let addTransactionsUseCase: any AddTransactionsUseCase

    /// 카테고리 목록을 가져오는 곳.
    @ObservationIgnored private let fetchTransactionCategoriesUseCase: any FetchTransactionCategoriesUseCase

    /// 내역추가 상태를 만든다. `recordDate`는 처음 기록할 날짜이고, 고를 수 있는 날이어야 한다.
    public init(
        recordDate: Date,
        addTransactionsUseCase: any AddTransactionsUseCase,
        fetchTransactionCategoriesUseCase: any FetchTransactionCategoriesUseCase
    ) {
        self.recordDate = Calendar.gregorian.startOfDay(for: recordDate)
        self.addTransactionsUseCase = addTransactionsUseCase
        self.fetchTransactionCategoriesUseCase = fetchTransactionCategoriesUseCase
    }
}

// MARK: - 불러오기

extension AddTransactionViewModel {

    /// 카테고리를 아직 못 불러왔고 불러오는 중도 아니면 불러온다.
    /// 화면이 나타날 때와 카테고리 시트를 열 때, "다시 시도"를 누를 때 뷰가 부른다.
    func loadIfNeeded() async {
        switch self.categoriesLoadState {
        case .loading, .loaded:
            return
        case .failed, nil:
            break
        }

        self.categoriesLoadState = .loading

        do {
            let categories = try await self.fetchTransactionCategoriesUseCase.execute()
            self.categoriesLoadState?.receive(categories)
        } catch {
            self.categoriesLoadState?.fail()
        }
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

    /// 고른 카테고리를 입력 줄에 넣는다. 입력 줄의 단계는 그대로 둔다.
    func selectCategory(_ category: TransactionCategory) {
        self.currentDraft.category = category
    }

    /// 내용을 `content`로 바꾼다. 최대 글자 수를 넘으면 받지 않고 이전 내용을 둔다.
    func updateContent(_ content: String) {
        guard content.count <= LedgerPolicy.maximumContentLength else {
            return
        }

        self.currentDraft.content = content
    }

    /// 입력한 글자로 금액을 바꾼다. 숫자와 쉼표만 받고, 비우면 0이다. 받지 않은 입력은 이전 금액을 둔다.
    /// 최대 금액을 넘어 받지 않았으면 `true`를 돌려준다. 화면이 이때 안내 토스트를 띄운다.
    /// 예: `"4,500"` → `4500`, `false` / `""` → `0`, `false` / `"1.5"` → 받지 않음, `false` / `"100,000,000"` → 받지 않음,
    /// `true`.
    func updateAmount(text: String) -> Bool {
        let digits = text.filter { $0 != "," }
        guard digits.allSatisfy({ $0.isASCII && $0.isWholeNumber }) else {
            return false
        }

        // 자릿수가 많아 Int로 바꿀 수 없는 값도 최대 금액을 넘은 것으로 본다.
        let amount = digits.isEmpty ? 0 : Int(digits)
        guard let amount, amount <= LedgerPolicy.maximumAmount else {
            return true
        }

        self.currentDraft.amount = amount
        return false
    }

    /// 금액 단계로 넘어간다. 카테고리나 내용이 없으면 그대로 둔다.
    func proceedToAmount() {
        guard self.currentDraft.canProceedToAmount else {
            return
        }

        self.currentDraft.step = .amount
    }

    /// 입력 줄을 쌓고 빈 입력 줄을 연다. 다 채우지 않은 줄과 저장 중에는 쌓지 않는다.
    func addDraft() {
        guard self.currentDraft.isComplete, !self.isRecording else {
            return
        }

        self.addedDrafts.append(self.currentDraft)
        self.currentDraft = TransactionDraft()
    }

    /// 쌓아 둔 줄을 지운다. 저장 중에는 저장할 줄과 보이는 줄이 어긋나지 않게 무시한다.
    func removeAddedDraft(id: TransactionDraft.ID) {
        guard !self.isRecording else {
            return
        }

        self.addedDrafts.removeAll { $0.id == id }
    }
}

// MARK: - 기록

extension AddTransactionViewModel {

    /// 기록할 수 있는지. 쌓아 둔 줄이 있고 저장 중이 아니어야 한다.
    var canRecord: Bool {
        !self.addedDrafts.isEmpty && !self.isRecording
    }

    /// 입력한 게 하나라도 있는지. 화면이 닫기 전에 확인을 받을지 정할 때 쓴다.
    var hasUnsavedInput: Bool {
        !self.addedDrafts.isEmpty || self.currentDraft.category != nil
    }

    /// 쌓아 둔 줄을 화면의 날짜로 저장한다. 성공하면 쌓아 둔 줄을 비우고 `true`를 돌려준다.
    /// 기록할 수 없는 상태면 아무것도 하지 않고 `false`를 돌려준다. 저장하지 못하면 입력을 그대로 두고 에러를 던진다.
    func record() async throws -> Bool {
        guard self.canRecord else {
            return false
        }

        self.isRecording = true
        defer { self.isRecording = false }

        let transactions = self.addedDrafts.compactMap { draft in
            draft.category.map {
                (category: $0, amount: draft.amount, content: draft.trimmedContent, date: self.recordDate)
            }
        }

        try await self.addTransactionsUseCase.execute(transactions)

        // 저장한 줄이 다시 저장되지 않게 비운다.
        self.addedDrafts.removeAll()
        return true
    }
}
