import ShouldIBuyDomain

// MARK: - CommentVisibility

/// 댓글 공개 범위를 서버가 부르는 이름. 댓글을 보낼 때와 받을 때 같이 쓴다.
enum CommentVisibility: String, Codable, Sendable {

    /// 전체.
    case all = "ALL"

    /// 댓글 작성자와 같은 그룹 멤버와 글 작성자만.
    case membersOnly = "MEMBERS_ONLY"

    /// 도메인의 공개 범위로 만든다.
    init(_ visibility: ShouldIBuyComment.Visibility) {
        switch visibility {
        case .everyone:
            self = .all
        case .members:
            self = .membersOnly
        }
    }

    /// 도메인의 공개 범위로 바꾼다.
    func toDomain() -> ShouldIBuyComment.Visibility {
        switch self {
        case .all:
            .everyone
        case .membersOnly:
            .members
        }
    }
}

// MARK: - CommentCreateRequest

/// `POST /api/v1/should-i-buys/{id}/comments`의 바디. 답글과 사진은 아직 보내지 않는다.
struct CommentCreateRequest: Encodable, Sendable {

    /// 내용.
    let content: String

    /// 공개 범위.
    let visibility: CommentVisibility
}
