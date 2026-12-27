import Foundation

import Network
import ShouldIBuyDomain

// MARK: - ShouldIBuyAPI

/// 살까말까 글과 투표 API의 명세서 모음.
enum ShouldIBuyAPI {

    /// 모든 살까말까 API의 앞 경로.
    private static let basePath = "/api/v1/should-i-buys"

    /// 투표 중인 글 목록. 예: `GET /api/v1/should-i-buys?scope=GROUP`.
    static func fetchSummaries(scope: Scope) -> Endpoint<ShouldIBuyListResponse> {
        Endpoint(path: self.basePath, queryItems: [URLQueryItem(name: "scope", value: scope.rawValue)])
    }

    static func create(_ body: VoteCreateRequest) -> Endpoint<CreatedVoteResponse> {
        Endpoint(path: self.basePath, method: .post, body: body)
    }
}

// MARK: - ShouldIBuyAPI.Scope

extension ShouldIBuyAPI {

    /// 투표 중인 글 목록에서 누구의 글을 받을지. 원시값은 서버가 받는 값이다.
    enum Scope: String {

        /// 내 그룹들에 올라온 남의 글.
        case group = "GROUP"

        /// 내가 쓴 글.
        case mine = "MINE"
    }
}
