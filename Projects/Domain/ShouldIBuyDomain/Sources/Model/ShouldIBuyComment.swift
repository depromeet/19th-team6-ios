import Foundation

import GroupDomain
import UserDomain

// MARK: - ShouldIBuyComment

/// 살까말까에 달린 댓글.
public struct ShouldIBuyComment: Identifiable, Equatable, Sendable {

    /// 식별자.
    public let id: Int64

    /// 내가 쓴 댓글인지.
    public let isMine: Bool

    /// 댓글이 달린 살까말까 ID.
    public let shouldIBuyID: ShouldIBuy.ID

    /// 작성 시각.
    public let createdAt: Date

    /// 공개 범위.
    public let visibility: Visibility

    /// 댓글의 내용. 내가 볼 수 없는 댓글이면 `.private`이다. 볼 수 있는지는 서버가 판단해 내려준다.
    public let body: Body

    /// 답글. 오래된 순이다. 답글에는 다시 답글을 달 수 없어서, 답글이면 빈 배열이다.
    public let replies: [ShouldIBuyComment]

    /// 댓글을 만든다.
    public init(
        id: Int64,
        isMine: Bool,
        shouldIBuyID: ShouldIBuy.ID,
        createdAt: Date,
        visibility: Visibility,
        body: Body,
        replies: [ShouldIBuyComment]
    ) {
        self.id = id
        self.isMine = isMine
        self.shouldIBuyID = shouldIBuyID
        self.createdAt = createdAt
        self.visibility = visibility
        self.body = body
        self.replies = replies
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

// MARK: - ShouldIBuyComment.Body

public extension ShouldIBuyComment {

    /// 내가 볼 수 있는지에 따라 달라지는 댓글의 내용.
    enum Body: Equatable, Sendable {

        /// 볼 수 있는 댓글.
        case visible(Content)

        /// 공개 범위 때문에 볼 수 없는 댓글. 누가 무엇을 썼는지 알 수 없다.
        case `private`
    }
}

// MARK: - ShouldIBuyComment.Content

public extension ShouldIBuyComment {

    /// 볼 수 있는 댓글의 작성자와 내용.
    struct Content: Equatable, Sendable {

        /// 작성자 프로필.
        public let author: UserProfile

        /// 글 작성자가 쓴 댓글인지.
        public let isPostAuthor: Bool

        /// 글이 올라온 그룹 중 댓글 작성자가 속한 그룹. 없으면 빈 배열이다.
        public let authorGroups: [GroupSummary]

        /// 댓글 작성 시 작성자가 투표한 쪽. 투표하지 않았으면 `nil`이다.
        public let authorVotedChoice: Vote.Choice?

        /// 본문. 사진만 올렸으면 `nil`이다.
        public let text: String?

        /// 첨부한 사진 주소. 보여 줄 순서대로이고, 없으면 빈 배열이다.
        public let imageURLs: [URL]

        /// 댓글 내용을 만든다.
        public init(
            author: UserProfile,
            isPostAuthor: Bool,
            authorGroups: [GroupSummary],
            authorVotedChoice: Vote.Choice?,
            text: String?,
            imageURLs: [URL]
        ) {
            self.author = author
            self.isPostAuthor = isPostAuthor
            self.authorGroups = authorGroups
            self.authorVotedChoice = authorVotedChoice
            self.text = text
            self.imageURLs = imageURLs
        }
    }
}

// MARK: - 지우기

public extension [ShouldIBuyComment] {

    /// 댓글이나 답글 하나를 뺀 목록. 댓글을 빼면 그 답글도 함께 빠지고, 없는 ID면 그대로다.
    /// 예: `[댓글1(답글2, 답글3)]`에서 답글2를 빼면 `[댓글1(답글3)]`
    func removing(id: ShouldIBuyComment.ID) -> [ShouldIBuyComment] {
        self.filter { $0.id != id }.map { comment in
            ShouldIBuyComment(
                id: comment.id,
                isMine: comment.isMine,
                shouldIBuyID: comment.shouldIBuyID,
                createdAt: comment.createdAt,
                visibility: comment.visibility,
                body: comment.body,
                replies: comment.replies.filter { $0.id != id }
            )
        }
    }
}
