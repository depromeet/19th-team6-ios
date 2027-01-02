import Foundation

import DataProviderUtils
import TransactionDomain

// MARK: - RecentTransactionResponse

/// 서버가 주는 이전 내역 한 건. 내용과 금액이 같은 내역을 하나로 합친 것이다.
struct RecentTransactionResponse: Decodable, Sendable {

    /// 사용자가 입력한 내용.
    let content: String

    /// 금액(원).
    let amount: Int

    /// 이 내용과 금액으로 마지막에 적은 내역의 날짜. 예: `"2026-12-18"`.
    let lastUsedDate: String
}

// MARK: - 도메인 변환

extension RecentTransactionResponse {

    /// 도메인 내역으로 바꾼다. 응답에 없는 `id`와, 요청할 때 쓴 `category`를 받는다. 날짜 형식이 다르면 에러를 던진다.
    func toDomain(id: Int64, category: TransactionCategory) throws -> Transaction {
        try Transaction(
            id: id,
            category: category,
            amount: self.amount,
            content: self.content,
            date: ServerDate.date(from: self.lastUsedDate)
        )
    }
}
