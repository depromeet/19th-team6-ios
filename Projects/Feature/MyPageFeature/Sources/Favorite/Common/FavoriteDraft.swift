import Foundation

import TransactionDomain

// MARK: - FavoriteDraft

/// 시트에서 입력 중인 즐겨찾기. 추가 시트와 수정 시트가 같이 쓴다.
struct FavoriteDraft: Equatable {

    /// 고른 카테고리. 카테고리를 고른 뒤에 시트가 열리므로 항상 있다.
    var category: TransactionCategory

    /// 입력한 내용. 앞뒤 공백도 그대로 든다.
    var content: String

    /// 입력한 금액(원). 아직 입력하지 않았으면 0이다.
    var amount: Int

    /// 저장할 내용. 입력한 내용에서 앞뒤 공백을 뺀다.
    var trimmedContent: String {
        self.content.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// 금액이 최댓값에 닿았는지. 더 큰 금액은 입력할 수 없다고 안내할 때 쓴다.
    var hasReachedMaximumAmount: Bool {
        self.amount >= FavoritePolicy.maximumAmount
    }

    /// 저장할 만큼 채웠는지. 내용이 비었거나 공백뿐이거나, 금액이 0이면 `false`다.
    var isComplete: Bool {
        !self.trimmedContent.isEmpty && self.amount > 0
    }
}
