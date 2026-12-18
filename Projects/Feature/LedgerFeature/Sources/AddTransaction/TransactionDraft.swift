import Foundation

import TransactionDomain

// MARK: - TransactionDraft

/// 내역추가 화면에서 입력 중이거나 쌓아 둔 한 줄. 기록할 때 화면의 날짜를 붙여 `Transaction`으로 바꾼다.
struct TransactionDraft: Identifiable {

    /// 입력 줄이 어느 단계까지 왔는지. 버튼 문구가 이 값을 따른다.
    enum Step {

        /// 내용을 입력하는 단계. 버튼은 "금액 입력하기"다.
        case content

        /// 금액을 입력하는 단계. 내용을 다시 고쳐도 이 단계에 머문다. 버튼은 "추가하기"다.
        case amount
    }

    /// 쌓아 둔 줄을 지울 때 가리키는 값.
    let id = UUID()

    /// 고른 카테고리. 아직 고르지 않은 빈 입력 줄이면 `nil`이다.
    var category: TransactionCategory?

    /// 입력한 내용. 앞뒤 공백은 기록할 때 뺀다.
    var content = ""

    /// 입력한 금액(원). 아직 입력하지 않았으면 0이다.
    var amount = 0

    /// 입력 줄의 단계. `proceedToAmount()`로만 바꾼다.
    private(set) var step: Step = .content

    /// 앞뒤 공백을 뺀 내용.
    var trimmedContent: String {
        self.content.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 금액 단계로 넘어갈 수 있는지. 카테고리와 내용이 있어야 한다.
    var canProceedToAmount: Bool {
        self.category != nil && !self.trimmedContent.isEmpty
    }

    /// 쌓을 수 있는지. 카테고리, 내용, 0보다 큰 금액이 모두 있어야 한다.
    var isComplete: Bool {
        self.canProceedToAmount && self.amount > 0
    }

    /// 금액 단계로 넘어간다. 카테고리나 내용이 없으면 그대로 둔다.
    mutating func proceedToAmount() {
        guard self.canProceedToAmount else {
            return
        }

        self.step = .amount
    }

    /// `date`에 기록할 내역을 만든다. 쌓을 수 없는 줄이면 `nil`이다.
    func makeTransaction(date: Date) -> Transaction? {
        guard self.isComplete, let category = self.category else {
            return nil
        }

        return Transaction(categoryID: category.id, amount: self.amount, content: self.trimmedContent, date: date)
    }
}
