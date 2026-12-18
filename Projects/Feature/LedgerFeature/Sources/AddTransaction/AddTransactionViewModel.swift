import Foundation
import Observation

import TransactionDomain

// MARK: - AddTransactionViewModel

/// 내역추가 화면의 상태. 입력 줄 하나와 쌓아 둔 줄들을 들고, 기록하면 쌓아 둔 줄을 화면의 날짜로 한 번에 저장한다.
@MainActor
@Observable
public final class AddTransactionViewModel {

    /// 기록할 날짜(0시). 처음엔 홈에서 선택한 날짜이고, 날짜 선택 시트에서 바꾼다.
    private(set) var recordDate: Date

    /// 날짜 계산 기준.
    let calendar: Calendar

    /// 고를 수 있는 카테고리 전체. 지출용과 수입용이 섞여 있다. 불러오기 전이면 빈 배열이다.
    private(set) var categories: [TransactionCategory] = []

    /// 맨 위에서 입력 중인 줄.
    private(set) var currentDraft = TransactionDraft()

    /// 쌓아 둔 줄. 먼저 추가한 줄이 앞이다.
    private(set) var addedDrafts: [TransactionDraft] = []

    /// 저장 중인지. 저장을 두 번 요청하지 못하게 한다.
    private(set) var isRecording = false

    /// 화면을 닫을 때 부른다. 화면을 띄운 쪽이 넣는다.
    @ObservationIgnored var onClose: (() -> Void)?

    /// 저장을 마쳤을 때 기록한 날짜(0시)를 넘겨 부른다. 화면을 띄운 쪽이 넣는다.
    @ObservationIgnored var onRecord: ((Date) -> Void)?

    /// 처음 불러오기를 시작했는지. `loadIfNeeded()`가 두 번 불러오지 않게 한다.
    @ObservationIgnored private var hasLoaded = false

    /// 쌓아 둔 줄을 저장하는 곳.
    @ObservationIgnored private let addTransactions: any AddTransactionsUseCase

    /// 카테고리 목록을 가져오는 곳.
    @ObservationIgnored private let fetchTransactionCategories: any FetchTransactionCategoriesUseCase

    /// 내역추가 상태를 만든다. `recordDate`는 처음 기록할 날짜이고, 고를 수 있는 범위 밖이면 가까운 끝으로 맞춘다.
    public init(
        recordDate: Date,
        addTransactions: any AddTransactionsUseCase,
        fetchTransactionCategories: any FetchTransactionCategoriesUseCase,
        calendar: Calendar = .current
    ) {
        let range = Self.selectableDays(calendar: calendar)
        self.recordDate = min(max(calendar.startOfDay(for: recordDate), range.lowerBound), range.upperBound)
        self.calendar = calendar
        self.addTransactions = addTransactions
        self.fetchTransactionCategories = fetchTransactionCategories
    }

    /// 고를 수 있는 날(0시)의 범위. 최소 지원 연도 1월 1일부터 지금 기준 오늘까지다.
    private static func selectableDays(calendar: Calendar) -> ClosedRange<Date> {
        let today = calendar.startOfDay(for: Date())
        let firstSupportedDay = LedgerPolicy.firstSupportedDay(calendar: calendar) ?? today
        return min(firstSupportedDay, today) ... today
    }
}

// MARK: - 불러오기

extension AddTransactionViewModel {

    /// 아직 안 불러왔으면 카테고리를 불러온다. 여러 번 불러도 처음 한 번만 불러온다.
    func loadIfNeeded() async {
        guard !self.hasLoaded else {
            return
        }

        self.hasLoaded = true

        // TODO: 카테고리 불러오기 실패 디자인이 나오면 안내 추가. 지금은 빈 시트로 둔다.
        guard let categories = try? await self.fetchTransactionCategories.execute() else {
            return
        }

        self.categories = categories
    }

    /// `type`용 카테고리. 시트의 지출, 수입 토글이 쓴다.
    func categories(of type: TransactionType) -> [TransactionCategory] {
        self.categories.filter { $0.type == type }
    }
}

// MARK: - 날짜

extension AddTransactionViewModel {

    /// `date`를 고를 수 있는지. 오늘 이후와 최소 지원 연도 이전은 고를 수 없다.
    func isSelectable(_ date: Date) -> Bool {
        Self.selectableDays(calendar: self.calendar).contains(self.calendar.startOfDay(for: date))
    }

    /// 기록할 날짜를 `date`로 바꾼다. 고를 수 없는 날짜면 무시한다.
    func selectDate(_ date: Date) {
        guard self.isSelectable(date) else {
            return
        }

        self.recordDate = self.calendar.startOfDay(for: date)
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
        self.currentDraft.proceedToAmount()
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

// MARK: - 기록과 닫기

extension AddTransactionViewModel {

    /// 기록할 수 있는지. 쌓아 둔 줄이 있고 저장 중이 아니어야 한다.
    var canRecord: Bool {
        !self.addedDrafts.isEmpty && !self.isRecording
    }

    /// 입력한 게 하나라도 있는지. 화면이 닫기 전에 확인을 받을지 정할 때 쓴다.
    var hasUnsavedInput: Bool {
        !self.addedDrafts.isEmpty
            || self.currentDraft.category != nil
            || !self.currentDraft.content.isEmpty
            || self.currentDraft.amount > 0
    }

    /// 쌓아 둔 줄을 화면의 날짜로 저장한다. 성공하면 쌓아 둔 줄을 비우고 `onRecord`를 부른 뒤 `true`를 돌려준다.
    /// 기록할 수 없는 상태면 아무것도 하지 않고 `false`를 돌려준다. 저장하지 못하면 입력을 그대로 두고 에러를 던진다.
    func record() async throws -> Bool {
        guard self.canRecord else {
            return false
        }

        self.isRecording = true
        defer { self.isRecording = false }

        let recordDate = self.recordDate
        let transactions = self.addedDrafts.compactMap { $0.makeTransaction(date: recordDate) }

        try await self.addTransactions.execute(transactions)

        // 저장한 줄이 다시 저장되지 않게 비운다.
        self.addedDrafts.removeAll()
        self.onRecord?(recordDate)
        return true
    }

    /// 입력을 버리고 화면을 닫는다. 저장 중에는 무시한다.
    func close() {
        guard !self.isRecording else {
            return
        }

        self.onClose?()
    }
}
