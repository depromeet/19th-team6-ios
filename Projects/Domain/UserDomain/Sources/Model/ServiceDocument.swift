import Foundation

// MARK: - ServiceDocument

/// 서비스가 공개하는 문서의 전문이다. 회원가입과 마이에서 같은 내용을 보여 준다.
public struct ServiceDocument: Sendable, Equatable {

    /// 문서의 이름. 예: "서비스 이용약관".
    public let title: String
    /// 이 내용이 적용되기 시작한 날짜다.
    public let effectiveDate: Date
    /// 서버가 준 순서대로 담은 조항이다.
    public let articles: [Article]

    /// 제목과 시행일, 조항을 담는다.
    public init(title: String, effectiveDate: Date, articles: [Article]) {
        self.title = title
        self.effectiveDate = effectiveDate
        self.articles = articles
    }
}

// MARK: - ServiceDocument.Kind

public extension ServiceDocument {

    /// 조회할 문서의 종류다.
    enum Kind: Sendable, Identifiable {

        /// 서비스 이용약관.
        case terms
        /// 개인정보 처리방침.
        case privacy

        /// 종류마다 문서가 하나뿐이라 종류 자체로 구분한다.
        public var id: Self { self }
    }
}

// MARK: - ServiceDocument.Article

public extension ServiceDocument {

    /// 문서를 이루는 조항 하나다.
    struct Article: Sendable, Equatable {

        /// 조항의 제목. 예: "제1조 (목적)".
        public let title: String
        /// 조항의 본문이다.
        public let content: String

        /// 제목과 본문을 담는다.
        public init(title: String, content: String) {
            self.title = title
            self.content = content
        }
    }
}
