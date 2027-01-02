import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyCommentSkeleton

/// 댓글을 처음 불러오는 동안 목록 자리에 보이는 회색 댓글 세 줄.
struct ShouldIBuyCommentSkeleton: View {

    /// 자리 표시로 쓸 댓글 내용. 줄마다 길이를 다르게 둔다.
    private static let texts = ["불러오는 중인 댓글이 들어갈 자리", "불러오는 중인 댓글", "불러오는 중인 조금 더 긴 댓글이 들어갈 자리"]

    /// 뷰 본문.
    var body: some View {
        VStack(spacing: 0) {
            ForEach(Self.texts, id: \.self) { text in
                ShouldIBuyCommentRowView(row: self.row(text: text), onMore: {})
            }
        }
        .skeleton()
    }

    /// 내용만 다른 자리 표시용 댓글 줄.
    private func row(text: String) -> ShouldIBuyCommentRow {
        ShouldIBuyCommentRow(
            comment: ShouldIBuyComment(
                id: 0,
                isMine: false,
                createdAt: .now,
                body: .visible(.init(
                    author: .init(id: 0, nickname: "닉네임", imageURL: nil),
                    isPostAuthor: false,
                    authorGroups: [],
                    authorVotedChoice: nil,
                    text: text,
                    imageURLs: []
                )),
                replies: []
            ),
            isReply: false,
            groupText: nil,
            voteBadge: nil
        )
    }
}

#Preview {
    ShouldIBuyCommentSkeleton()
        .padding(.horizontal, .s16)
}
