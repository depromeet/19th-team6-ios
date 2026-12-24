import Foundation

import ShouldIBuyDomain

// MARK: - ShouldIBuyCommentRow

/// 댓글 목록의 한 줄. 댓글에 화면용 그룹 글과 투표 배지를 붙인 값이다.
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

    /// 댓글이나 답글.
    let comment: ShouldIBuyComment

    /// 답글인지. 답글은 부모 댓글 아래에 들여서 보여 준다.
    let isReply: Bool

    /// 댓글 작성자의 그룹을 줄인 글. 예: "우리의 절약방 외 1개". 그룹이 없으면 `nil`이다.
    let groupText: String?

    /// 작성자의 투표 배지. 투표하지 않았거나 글 작성자이거나 볼 수 없는 댓글이면 `nil`.
    let voteBadge: VoteBadge?

    /// 볼 수 있는 댓글의 작성자와 내용. 볼 수 없는 댓글이면 `nil`이다.
    var visibleContent: ShouldIBuyComment.Content? {
        switch self.comment.body {
        case let .visible(content): content
        case .private: nil
        }
    }

    /// 댓글 식별자.
    var id: ShouldIBuyComment.ID {
        self.comment.id
    }
}
