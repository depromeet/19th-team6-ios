import Foundation

import ShouldIBuyDomain

// MARK: - CommentListResponse

/// `GET /api/v1/should-i-buys/{id}/comments`의 `data`. 쓰는 필드만 읽는다.
struct CommentListResponse: Decodable, Sendable {

    /// 댓글 목록. 오래된 순이다.
    let comments: [CommentResponse]
}

// MARK: - CommentResponse

/// 서버가 주는 댓글 하나. 쓰는 필드만 읽는다.
struct CommentResponse: Decodable, Sendable {

    /// 댓글 ID.
    let id: Int64

    /// 작성자. 가려진 댓글이면 `nil`이다.
    let author: ShouldIBuyAuthorResponse?

    /// 글 작성자가 쓴 댓글인지. 가려진 댓글이면 `false`다.
    let isPostAuthor: Bool

    /// 내가 쓴 댓글인지.
    let isMine: Bool

    /// 글이 올라온 그룹 중 댓글 작성자가 속한 그룹. 가려진 댓글이면 빈 배열이다.
    let groups: [ShouldIBuyGroupResponse]

    /// 작성 당시 작성자의 투표. 가려진 댓글이거나 투표 전이면 `nil`이다.
    let votedChoice: VoteChoiceResponse?

    /// 공개 범위.
    let visibility: CommentVisibility

    /// 공개 범위 때문에 나에게 가려졌는지.
    let isPrivate: Bool

    /// 내용. 가려진 댓글이거나 사진만 올렸으면 `nil`이다.
    let content: String?

    /// 사진 주소. 가려진 댓글이면 빈 배열이다.
    let imageUrls: [URL]

    /// 작성 시각(한국 시간). 예: `"2026-12-20T04:48:05"`.
    let createdAt: String

    /// 댓글에 달린 대댓글. 오래된 순이고, 없으면 빈 배열이다.
    let replies: [CommentResponse]
}

// MARK: - 도메인 변환

extension CommentResponse {

    /// 도메인 댓글로 바꾼다.
    func toDomain() throws -> ShouldIBuyComment {
        try ShouldIBuyComment(
            id: self.id,
            isMine: self.isMine,
            createdAt: ServerDateTime.date(from: self.createdAt),
            visibility: self.visibility.toDomain(),
            body: self.body(),
            replies: self.replies.map { try $0.toDomain() }
        )
    }

    /// 도메인 댓글의 내용으로 바꾼다. 볼 수 있는 댓글인데 작성자가 없으면 오류를 던진다.
    private func body() throws -> ShouldIBuyComment.Body {
        guard !self.isPrivate else { return .private }

        guard let author = self.author else {
            throw ShouldIBuyRemoteError.missingValue(field: "author")
        }

        return try .visible(.init(
            author: author.toDomain(),
            isPostAuthor: self.isPostAuthor,
            authorGroups: self.groups.map { $0.toDomain() },
            authorVotedChoice: self.votedChoice?.toDomain(),
            text: self.content,
            imageURLs: self.imageUrls
        ))
    }
}
