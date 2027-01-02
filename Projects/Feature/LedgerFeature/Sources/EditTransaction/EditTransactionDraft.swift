import Foundation

import TransactionDomain

// MARK: - EditTransactionDraft

/// 내역 수정 시트에서 고치는 중인 값. 저장해 둔 내역으로 채운 채 시작한다.
struct EditTransactionDraft {

    /// 고른 카테고리.
    var category: TransactionCategory

    /// 입력한 내용. 앞뒤 공백도 그대로 든다.
    var content: String

    /// 입력한 금액(원). 칸을 비우면 0이다.
    var amount: Int

    /// 내역이 속할 날짜.
    var date: Date

    /// 저장할 내용. 입력한 내용에서 앞뒤 공백을 뺀다.
    var trimmedContent: String {
        self.content.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 금액이 최댓값에 닿았는지. 더 큰 금액은 입력할 수 없다고 안내할 때 쓴다.
    var hasReachedMaximumAmount: Bool {
        self.amount >= LedgerPolicy.maximumAmount
    }

    /// 저장할 만큼 채웠는지. 내용이 비었거나 공백뿐이거나, 금액이 0이면 `false`다.
    var isComplete: Bool {
        !self.trimmedContent.isEmpty && self.amount > 0
    }
}
