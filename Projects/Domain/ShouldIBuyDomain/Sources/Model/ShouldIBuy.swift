import Foundation

// MARK: - ShouldIBuy

/// 친구들에게 살지 말지 묻는 고민 하나.
public struct ShouldIBuy: Identifiable, Equatable, Sendable {

    /// 식별자.
    public let id: String

    /// 작성자 ID.
    public let authorID: String

    /// 공유한 그룹 ID.
    public let groupIDs: Set<String>

    /// 커뮤니티에도 공개하는지 나타낸다.
    public let isPublic: Bool

    /// 올린 시각.
    public let createdAt: Date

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
        groupIDs: Set<String>,
        isPublic: Bool = false,
        createdAt: Date,
        title: String,
        content: String,
        vote: Vote
    ) {
        self.id = id
        self.authorID = authorID
        self.groupIDs = groupIDs
        self.isPublic = isPublic
        self.createdAt = createdAt
        self.title = title
        self.content = content
        self.vote = vote
    }
}
