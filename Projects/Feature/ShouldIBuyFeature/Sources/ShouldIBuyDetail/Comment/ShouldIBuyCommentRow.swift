import Foundation

import ShouldIBuyDomain

// MARK: - ShouldIBuyCommentRow

/// 댓글 목록의 한 줄.
struct ShouldIBuyCommentRow: Identifiable, Equatable {

    /// 작성자의 투표 배지 종류.
    enum VoteBadge: Equatable {

        /// 사.
        case buy

        /// 사지마.
        case notBuy

        /// A/B 중 고른 상품. 순서는 0부터다.
        case option(index: Int)
    }

    /// 댓글.
    let comment: ShouldIBuyComment

    /// 대댓글인지.
    let isReply: Bool

    /// 작성자의 그룹. 예: "우리의 절약방 외 1개". 없으면 `nil`이다.
    let groupText: String?

    /// 작성자의 투표 배지. 보여 줄 배지가 없으면 `nil`이다.
    let voteBadge: VoteBadge?

    /// 볼 수 있는 댓글의 작성자와 내용. 볼 수 없는 댓글이면 `nil`이다.
    var visibleContent: ShouldIBuyComment.Content? {
        switch self.comment.body {
        case let .visible(content): content
        case .private: nil
        }
    }

    /// "댓글 달기"를 보여 줄지. 대댓글이거나 볼 수 없는 댓글이면 `false`다.
    var showsReplyLabel: Bool {
        !self.isReply && self.visibleContent != nil
    }

    /// 댓글 식별자.
    var id: ShouldIBuyComment.ID {
        self.comment.id
    }
}
