import Foundation

import GroupDomain
import UserDomain

// MARK: - ShouldIBuyComment

/// 살까말까에 달린 댓글.
public struct ShouldIBuyComment: Identifiable, Equatable, Sendable {

    /// 식별자.
    public let id: String

    /// 작성자 프로필. 볼 수 없는 댓글이면 `nil`이다.
    public let author: UserProfile?

    /// 글 작성자가 쓴 댓글인지.
    public let isPostAuthor: Bool

    /// 글이 올라온 그룹 중 댓글 작성자가 속한 그룹. 없거나 볼 수 없는 댓글이면 빈 배열이다.
    public let authorGroups: [GroupSummary]

    /// 내가 쓴 댓글인지.
    public let isMine: Bool

    /// 댓글이 달린 살까말까 ID.
    public let shouldIBuyID: ShouldIBuy.ID

    /// 작성 시각.
    public let createdAt: Date

    /// 댓글 내용.
    public let content: Content?

    /// 댓글 작성 시 작성자가 투표한 쪽. 투표하지 않았거나 볼 수 없는 댓글이면 `nil`이다.
    public let authorVotedChoice: Vote.Choice?

    /// 공개 범위.
    public let visibility: Visibility

    /// 내가 볼 수 없는 비공개 댓글인지. 서버가 판단해 내려준다.
    public let isPrivate: Bool

    /// 댓글을 만든다.
    public init(
        id: String,
        author: UserProfile?,
        isPostAuthor: Bool,
        authorGroups: [GroupSummary],
        isMine: Bool,
        shouldIBuyID: ShouldIBuy.ID,
        createdAt: Date,
        content: Content?,
        authorVotedChoice: Vote.Choice?,
        visibility: Visibility,
        isPrivate: Bool
    ) {
        self.id = id
        self.author = author
        self.isPostAuthor = isPostAuthor
        self.authorGroups = authorGroups
        self.isMine = isMine
        self.shouldIBuyID = shouldIBuyID
        self.createdAt = createdAt
        self.content = content
        self.authorVotedChoice = authorVotedChoice
        self.visibility = visibility
        self.isPrivate = isPrivate
    }
}

// MARK: - ShouldIBuyComment.Visibility

public extension ShouldIBuyComment {

    /// 댓글을 볼 수 있는 범위.
    enum Visibility: Equatable, Sendable {

        /// 전체. 글쓴이가 글을 올린 그룹 사람 모두.
        case everyone

        /// 멤버. 글쓴이와, 댓글 작성자가 속한 그룹 사람.
        case members
    }
}

// MARK: - ShouldIBuyComment.Content

public extension ShouldIBuyComment {

    /// 댓글 내용.
    struct Content: Equatable, Sendable {

        /// 본문.
        public let text: String

        /// 첨부한 사진 주소.
        public let imageURL: URL?

        /// 댓글 내용을 만든다.
        public init(text: String, imageURL: URL?) {
            self.text = text
            self.imageURL = imageURL
        }
    }
}
