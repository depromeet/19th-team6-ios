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

    static func create(_ body: VoteCreateRequest) -> Endpoint<ShouldIBuyDetailResponse> {
        Endpoint(path: self.basePath, method: .post, body: body)
    }

    /// 글 하나의 상세. 예: `GET /api/v1/should-i-buys/1`.
    static func fetchDetail(id: ShouldIBuy.ID) -> Endpoint<ShouldIBuyDetailResponse> {
        Endpoint(path: self.path(id: id))
    }

    /// 투표하거나 다른 쪽으로 바꾼다. 예: `PUT /api/v1/should-i-buys/1/vote`.
    static func vote(id: ShouldIBuy.ID, request: VoteRequest) -> Endpoint<ShouldIBuyDetailResponse> {
        Endpoint(path: "\(self.path(id: id))/vote", method: .put, body: request)
    }

    /// 투표를 취소한다. 예: `DELETE /api/v1/should-i-buys/1/vote`.
    static func cancelVote(id: ShouldIBuy.ID) -> Endpoint<ShouldIBuyDetailResponse> {
        Endpoint(path: "\(self.path(id: id))/vote", method: .delete)
    }

    /// 결정을 남기며 마감한다. 예: `POST /api/v1/should-i-buys/1/decision`.
    static func decide(id: ShouldIBuy.ID, request: DecisionRequest) -> Endpoint<ShouldIBuyDetailResponse> {
        Endpoint(path: "\(self.path(id: id))/decision", method: .post, body: request)
    }

    /// 글을 지운다. 예: `DELETE /api/v1/should-i-buys/1`.
    static func delete(id: ShouldIBuy.ID) -> Endpoint<EmptyResponse> {
        Endpoint(path: self.path(id: id), method: .delete)
    }

    /// 글 하나를 가리키는 경로. 예: `1` → `/api/v1/should-i-buys/1`
    private static func path(id: ShouldIBuy.ID) -> String {
        "\(self.basePath)/\(id)"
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
