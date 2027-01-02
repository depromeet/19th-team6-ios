import Network
import ShouldIBuyDomain

// MARK: - RemoteShouldIBuyCommentRepository

/// 서버 API로 살까말까 댓글을 가져오고, 올리고, 지우는 구현. 받은 댓글을 들고 있지 않는다.
public struct RemoteShouldIBuyCommentRepository: Sendable {

    /// 서버에 요청을 보내는 통로.
    private let client: APIClient

    /// 구현을 만든다.
    public init(client: APIClient) {
        self.client = client
    }
}

// MARK: - ShouldIBuyCommentRepository

extension RemoteShouldIBuyCommentRepository: ShouldIBuyCommentRepository {

    /// 글에 달린 댓글을 서버에서 받아 돌려준다. 순서는 서버가 준 그대로다.
    public func fetchComments(shouldIBuyID: ShouldIBuy.ID) async throws -> [ShouldIBuyComment] {
        let endpoint = ShouldIBuyCommentAPI.fetchComments(shouldIBuyID: shouldIBuyID)
        let response: CommentListResponse = try await self.client.sendShouldIBuy(endpoint)

        return try response.comments.map { try $0.toDomain() }
    }

    /// 댓글을 서버에 올리고, 응답으로 온 댓글을 돌려준다.
    public func addComment(
        shouldIBuyID: ShouldIBuy.ID,
        text: String,
        visibility: ShouldIBuyComment.Visibility
    ) async throws -> ShouldIBuyComment {
        let request = CommentCreateRequest(content: text, visibility: CommentVisibility(visibility))
        let endpoint = ShouldIBuyCommentAPI.addComment(shouldIBuyID: shouldIBuyID, request: request)

        return try await self.client.sendShouldIBuy(endpoint).toDomain()
    }

    /// 내 댓글을 서버에서 지운다. 지운 뒤의 목록은 돌려주지 않는다.
    public func deleteComment(id: ShouldIBuyComment.ID, shouldIBuyID: ShouldIBuy.ID) async throws {
        _ = try await self.client.sendShouldIBuy(ShouldIBuyCommentAPI.deleteComment(id: id, shouldIBuyID: shouldIBuyID))
    }
}
