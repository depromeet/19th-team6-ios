import Network
import ShouldIBuyDomain

// MARK: - RemoteShouldIBuyCommentRepository

/// 서버 API로 살까말까 댓글을 가져오고, 올리고, 지우는 구현. 받은 댓글을 들고 있지 않는다.
public struct RemoteShouldIBuyCommentRepository: Sendable {

    /// 서버에 요청을 보내는 통로. App이 만든 하나를 여러 Repository가 같이 쓴다.
    private let client: APIClient

    /// 구현을 만든다.
    public init(client: APIClient) {
        self.client = client
    }
}

// MARK: - ShouldIBuyCommentRepository

extension RemoteShouldIBuyCommentRepository: ShouldIBuyCommentRepository {

    public func fetchComments(shouldIBuyID: ShouldIBuy.ID) async throws -> [ShouldIBuyComment] {
        let endpoint = ShouldIBuyCommentAPI.fetchComments(shouldIBuyID: shouldIBuyID)
        let response: CommentListResponse = try await self.client.send(endpoint)

        return try response.comments.map { try $0.toDomain() }
    }

    public func addComment(
        shouldIBuyID: ShouldIBuy.ID,
        text: String,
        visibility: ShouldIBuyComment.Visibility
    ) async throws {
        let request = CommentCreateRequest(content: text, visibility: CommentVisibility(visibility))
        _ = try await self.client.send(ShouldIBuyCommentAPI.addComment(shouldIBuyID: shouldIBuyID, request: request))
    }

    public func deleteComment(id: ShouldIBuyComment.ID, shouldIBuyID: ShouldIBuy.ID) async throws {
        _ = try await self.client.send(ShouldIBuyCommentAPI.deleteComment(id: id, shouldIBuyID: shouldIBuyID))
    }
}
