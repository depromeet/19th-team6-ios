import Foundation

import UserDomain

// MARK: - ShouldIBuy

/// 친구들에게 살지 말지 묻는 고민 하나.
public struct ShouldIBuy: Identifiable, Equatable, Sendable {

    /// 식별자.
    public let id: Int64

    /// 작성자 프로필.
    public let author: UserProfile

    /// 제목.
    public let title: String

    /// 본문. 작성자가 쓰지 않았으면 `nil`이다.
    public let content: String?

    /// 투표.
    public let vote: Vote

    /// 살까말까를 만든다.
    public init(
        id: Int64,
        author: UserProfile,
        title: String,
        content: String?,
        vote: Vote
    ) {
        self.id = id
        self.author = author
        self.title = title
        self.content = content
        self.vote = vote
    }
}
