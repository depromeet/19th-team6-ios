import Foundation

import Network
import ShouldIBuyDomain

// MARK: - ShouldIBuyCommentAPI

/// 살까말까 댓글 API의 명세서 모음.
enum ShouldIBuyCommentAPI {

    /// 글에 달린 댓글. 예: `GET /api/v1/should-i-buys/1/comments`.
    static func fetchComments(shouldIBuyID: ShouldIBuy.ID) -> Endpoint<CommentListResponse> {
        Endpoint(path: self.path(shouldIBuyID: shouldIBuyID))
    }

    /// 댓글을 올린다. 예: `POST /api/v1/should-i-buys/1/comments`.
    /// 응답은 방금 올라간 댓글이다.
    static func addComment(shouldIBuyID: ShouldIBuy.ID, request: CommentCreateRequest) -> Endpoint<CommentResponse> {
        Endpoint(path: self.path(shouldIBuyID: shouldIBuyID), method: .post, body: request)
    }

    /// 댓글을 지운다. 예: `DELETE /api/v1/should-i-buys/1/comments/100`.
    static func deleteComment(id: ShouldIBuyComment.ID, shouldIBuyID: ShouldIBuy.ID) -> Endpoint<EmptyResponse> {
        Endpoint(path: "\(self.path(shouldIBuyID: shouldIBuyID))/\(id)", method: .delete)
    }

    /// 글의 댓글을 가리키는 경로. 예: `1` → `/api/v1/should-i-buys/1/comments`
    private static func path(shouldIBuyID: ShouldIBuy.ID) -> String {
        "/api/v1/should-i-buys/\(shouldIBuyID)/comments"
    }
}
