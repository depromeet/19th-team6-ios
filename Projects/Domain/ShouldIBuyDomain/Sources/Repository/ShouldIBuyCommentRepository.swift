import Foundation

/// 살까말까 댓글을 가져오고 올리고 지우는 저장소 규약.
public protocol ShouldIBuyCommentRepository: Sendable {

    /// 살까말까에 달린 댓글을 오래된 순으로 가져온다.
    func fetchComments(shouldIBuyID: ShouldIBuy.ID) async throws -> [ShouldIBuyComment]

    /// 내 댓글을 올린다.
    func addComment(
        shouldIBuyID: ShouldIBuy.ID,
        text: String,
        visibility: ShouldIBuyComment.Visibility
    ) async throws

    /// 살까말까에 달린 내 댓글이나 답글을 지운다. 댓글을 지우면 답글도 함께 지워지고, 살까말까의 댓글 수도 그만큼 줄어든다.
    func deleteComment(id: ShouldIBuyComment.ID, shouldIBuyID: ShouldIBuy.ID) async throws
}
