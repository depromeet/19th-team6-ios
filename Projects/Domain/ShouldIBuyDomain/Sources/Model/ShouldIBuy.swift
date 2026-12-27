import Foundation

// MARK: - ShouldIBuy

/// 친구들에게 살지 말지 묻는 고민 하나.
public struct ShouldIBuy: Identifiable, Equatable, Sendable {

    /// 식별자.
    public let id: String

    /// 작성자 ID.
    public let authorID: String

    /// 투표를 공개할 그룹과 커뮤니티 공개 여부.
    public let audience: VoteAudience

    /// 올린 시각. 목록 응답에는 포함되지 않는다.
    public let createdAt: Date?

    /// 제목.
    public let title: String

    /// 본문.
    public let content: String

    /// 투표.
    public var vote: Vote

    /// 살까말까를 만든다.
    public init(
        id: String,
        authorID: String,
        audience: VoteAudience,
        createdAt: Date?,
        title: String,
        content: String,
        vote: Vote
    ) {
        self.id = id
        self.authorID = authorID
        self.audience = audience
        self.createdAt = createdAt
        self.title = title
        self.content = content
        self.vote = vote
    }
}
