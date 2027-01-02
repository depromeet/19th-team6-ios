import Network
import UserDomain

// MARK: - TermsAPI

/// 이용약관과 개인정보 처리방침을 조회하는 요청을 만든다.
enum TermsAPI {

    /// 가입 전에도 열어야 해서 토큰 없이 부른다.
    static func fetchTerms(_ kind: ServiceDocument.Kind) -> Endpoint<TermsResponse> {
        Endpoint(path: "/api/v1/terms/\(self.type(of: kind))", requiresAuth: false)
    }

    /// 문서 종류를 서버의 `type` 값으로 바꾼다.
    private static func type(of kind: ServiceDocument.Kind) -> String {
        switch kind {
        case .terms: "SERVICE"
        case .privacy: "PRIVACY"
        }
    }
}
