import Foundation

import DataProviderUtils
import TransactionDomain

// MARK: - TransactionBulkRequest

/// `POST /api/v1/transactions/bulk`의 바디. 서버는 한 번에 1~20건을 받고, 하나라도 실패하면 모두 저장하지 않는다.
struct TransactionBulkRequest: Encodable, Sendable {

    /// 저장할 내역들.
    let transactions: [TransactionRequest]
}

// MARK: - TransactionRequest

/// 서버로 보내는 내역 한 건. 추가할 때와 수정할 때 모양이 같다.
struct TransactionRequest: Encodable, Sendable {

    /// 지출인지 수입인지. 카테고리의 종류와 같아야 한다.
    let type: TransactionTypeDTO

    /// 카테고리 ID.
    let categoryId: Int64

    /// 사용자가 입력한 내용.
    let content: String

    /// 금액(원).
    let amount: Int

    /// 내역 날짜. 예: `"2026-12-18"`.
    let date: String

    /// 도메인 값으로 바디를 만든다. 지출인지 수입인지는 카테고리를 따르고, 날짜는 기기 시간대의 그날이 된다.
    init(category: TransactionCategory, amount: Int, content: String, date: Date) {
        self.type = TransactionTypeDTO(category.type)
        self.categoryId = category.id
        self.content = content
        self.amount = amount
        self.date = ServerDate.dateString(from: date)
    }
}
