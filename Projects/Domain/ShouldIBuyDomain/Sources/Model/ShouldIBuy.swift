import Foundation

import UserDomain

// MARK: - ShouldIBuy

/// 친구들에게 살지 말지 묻는 고민 하나.
public struct ShouldIBuy: Identifiable, Equatable, Sendable {

    /// 식별자.
    public let id: String

    /// 작성자 프로필.
    public let author: UserProfile

    /// 공유한 그룹 ID.
    public let groupIDs: Set<String>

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
        author: UserProfile,
        groupIDs: Set<String>,
        createdAt: Date,
        title: String,
        content: String,
        vote: Vote
    ) {
        self.id = id
        self.author = author
        self.groupIDs = groupIDs
        self.createdAt = createdAt
        self.title = title
        self.content = content
        self.vote = vote
    }
}
