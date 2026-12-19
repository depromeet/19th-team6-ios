import Foundation

import ShouldIBuyDomain
import UserDomain

// MARK: - ShouldIBuyCommentRow

/// 댓글 목록의 한 줄. 댓글에 작성자와 그룹 이름을 붙여 화면에 보여 줄 모양으로 만든 값이다.
struct ShouldIBuyCommentRow: Identifiable, Equatable {

    /// 댓글 작성 당시 작성자가 투표한 쪽을 나타내는 배지.
    enum VoteBadge: Equatable {

        /// 사.
        case buy

        /// 사지마.
        case notBuy

        /// A/B 중 고른 상품. 몇 번째 상품인지(0부터)를 담는다.
        case option(index: Int)
    }

    /// 댓글.
    let comment: ShouldIBuyComment

    /// 작성자 프로필. 가져오지 못했으면 `nil`.
    let author: UserProfile?

    /// 글 작성자와 댓글 작성자가 함께 속한 그룹을 줄인 글. 함께 속한 그룹이 없으면 `nil`.
    let groupText: String?

    /// 글 작성자가 쓴 댓글인지.
    let isWriter: Bool

    /// 작성자의 투표 배지. 투표하지 않았거나 글 작성자면 `nil`.
    let voteBadge: VoteBadge?

    /// 댓글 식별자.
    var id: ShouldIBuyComment.ID {
        self.comment.id
    }
}
