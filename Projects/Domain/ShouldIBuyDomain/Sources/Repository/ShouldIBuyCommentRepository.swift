import Foundation

/// 살까말까 댓글을 가져오고 올리고 지우는 저장소 규약.
public protocol ShouldIBuyCommentRepository: Sendable {

    /// 살까말까에 달린 댓글을 오래된 순으로 가져온다.
    func fetchComments(shouldIBuyID: ShouldIBuy.ID) async throws -> [ShouldIBuyComment]

    /// 내 댓글을 올리고, 올라간 댓글을 돌려준다.
    func addComment(
        shouldIBuyID: ShouldIBuy.ID,
        text: String,
        visibility: ShouldIBuyComment.Visibility
    ) async throws -> ShouldIBuyComment

    /// 살까말까에 달린 내 댓글을 지운다.
    func deleteComment(id: ShouldIBuyComment.ID, shouldIBuyID: ShouldIBuy.ID) async throws
}
