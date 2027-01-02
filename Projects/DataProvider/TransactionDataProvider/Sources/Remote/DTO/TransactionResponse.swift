import Foundation

import DataProviderUtils
import TransactionDomain

// MARK: - MonthlyTransactionsResponse

/// `GET /api/v1/transactions`의 `data`. 쓰는 필드만 읽는다.
struct MonthlyTransactionsResponse: Decodable, Sendable {

    /// 그 달의 내역. 서버는 날짜 내림차순, 같은 날은 최신 등록순으로 준다.
    let transactions: [TransactionResponse]
}

// MARK: - TransactionResponse

/// 서버가 주는 내역 한 건. 쓰는 필드만 읽는다.
struct TransactionResponse: Decodable, Sendable {

    /// 서버가 발급한 내역 ID.
    let id: Int64

    /// 지출인지 수입인지.
    let type: TransactionTypeDTO

    /// 내역이 가리키는 카테고리 ID.
    let categoryId: Int64

    /// 내역이 가리키는 카테고리의 이름.
    let categoryName: String

    /// 내역이 가리키는 카테고리의 아이콘 키. 예: `"food"`.
    let categoryIconKey: String

    /// 내역이 가리키는 카테고리가 기본 카테고리인지. 사용자가 추가한 카테고리면 `false`다.
    let categoryIsDefault: Bool

    /// 사용자가 입력한 내용.
    let content: String

    /// 금액(원).
    let amount: Int

    /// 내역 날짜. 예: `"2026-12-18"`.
    let date: String
}

// MARK: - 도메인 변환

extension TransactionResponse {

    /// 도메인 내역으로 바꾼다. 날짜는 기기 시간대의 그날 0시가 된다. 날짜 형식이 다르면 에러를 던진다.
    func toDomain() throws -> Transaction {
        try Transaction(
            id: self.id,
            category: TransactionCategory(
                id: self.categoryId,
                name: self.categoryName,
                iconKey: self.categoryIconKey,
                type: self.type.toDomain(),
                isDefault: self.categoryIsDefault
            ),
            amount: self.amount,
            content: self.content,
            date: ServerDate.date(from: self.date)
        )
    }
}
