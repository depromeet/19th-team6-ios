import DataProviderUtils
import UserDomain

// MARK: - TermsResponse

/// `GET /api/v1/terms/{type}`의 `data`. 요청한 종류를 이미 알고 있어 `type`은 읽지 않는다.
struct TermsResponse: Decodable, Sendable {

    /// 조항 하나.
    struct Article: Decodable, Sendable {

        /// 조항의 제목.
        let title: String
        /// 조항의 본문.
        let content: String
    }

    /// 문서의 이름.
    let title: String
    /// 시행일. 예: `"2027-01-01"`.
    let effectiveDate: String
    /// 조항 목록.
    let articles: [Article]

    /// 시행일을 날짜로 바꿔 문서로 옮긴다. 날짜 형식이 다르면 에러를 던진다.
    func toDomain() throws -> ServiceDocument {
        try ServiceDocument(
            title: self.title,
            effectiveDate: ServerDate.date(from: self.effectiveDate),
            articles: self.articles.map { ServiceDocument.Article(title: $0.title, content: $0.content) }
        )
    }
}
