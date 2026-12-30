import ShouldIBuyDomain

// MARK: - ShouldIBuyMenuItem

/// 더보기 메뉴에서 고를 수 있는 일.
enum ShouldIBuyMenuItem: Hashable {

    /// 투표 마감하기.
    case closeVote

    /// 글 삭제하기.
    case deletePost

    /// 댓글 삭제하기.
    case deleteComment(ShouldIBuyComment.ID)
}
