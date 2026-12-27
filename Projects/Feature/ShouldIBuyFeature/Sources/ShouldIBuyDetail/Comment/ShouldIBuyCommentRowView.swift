import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyCommentRowView

/// 댓글 한 줄. 대댓글이면 들여서 보여 준다.
struct ShouldIBuyCommentRowView: View {

    /// 보여 줄 댓글.
    let row: ShouldIBuyCommentRow

    /// 더보기를 눌렀을 때 할 일.
    let onMore: () -> Void

    /// 뷰 본문.
    var body: some View {
        HStack(alignment: .top, spacing: .s8) {
            self.avatar
            VStack(alignment: .leading, spacing: .s6) {
                self.meta
                self.content
                if self.row.showsReplyLabel {
                    self.replyLabel
                }
            }
            if self.row.comment.isMine {
                self.moreButton
            }
        }
        .padding(.vertical, .s12)
        .padding(.leading, self.row.isReply ? Constants.replyIndent : 0)
    }

    /// 더보기 버튼. 내 댓글에만 보인다.
    private var moreButton: some View {
        Button(action: self.onMore) {
            IconView(.more, size: .s16)
                .foregroundStyle(.textIconTertiary)
                .frame(width: Constants.moreTapSize, height: Constants.moreTapSize)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("더보기")
    }

    // MARK: 프로필

    /// 프로필 이미지와 투표 배지.
    private var avatar: some View {
        Avatar(url: self.row.visibleContent?.author.imageURL, size: self.row.isReply ? .s24 : .s32)
            .overlay(alignment: .bottom) {
                if let badge = self.row.voteBadge {
                    self.badge(badge)
                        .offset(y: Constants.badgeOverhang)
                }
            }
    }

    /// 투표 배지.
    private func badge(_ badge: ShouldIBuyCommentRow.VoteBadge) -> some View {
        Group {
            switch badge {
            case .buy:
                IconView(.like, size: .s12)
                    .foregroundStyle(Color.brand600)
            case .notBuy:
                IconView(.dislike, size: .s12)
                    .foregroundStyle(Color.textIconDanger)
            case let .option(index):
                Text(ShouldIBuyOptionTabs.letter(at: index))
                    .typography(.caption3, weight: .semibold)
                    .foregroundStyle(Color.brand600)
            }
        }
        .frame(width: Constants.badgeSize.width, height: Constants.badgeSize.height)
        .background(badge == .notBuy ? Color.bgDangerSubtle : Color.brand50, in: .capsule)
        .padding(Constants.badgeBorderWidth)
        .background(Color.bgWt, in: .capsule)
    }

    // MARK: 본문

    /// 이름, 그룹, 작성 시각이 있는 줄.
    private var meta: some View {
        HStack(spacing: .s6) {
            if let content = self.row.visibleContent {
                Text(content.author.nickname)
                    .typography(.caption1, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
            }
            if self.row.visibleContent?.isPostAuthor == true {
                Text("작성자")
                    .typography(.caption2, weight: .medium)
                    .foregroundStyle(Color.brand600)
            }
            if let groupText = self.row.groupText {
                HStack(spacing: .s2) {
                    IconView(.people, size: .s12)
                    Text(groupText)
                }
                .typography(.caption2)
                .foregroundStyle(.textIconTertiary)
            }
            Text(self.timeText)
                .typography(.caption2)
                .foregroundStyle(.textIconTertiary)
            if self.row.comment.visibility == .members {
                IconView(.lock, size: .s12)
                    .foregroundStyle(.textIconTertiary)
            }
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 댓글 내용. 볼 수 없는 댓글이면 안내 문구를 보여 준다.
    @ViewBuilder
    private var content: some View {
        switch self.row.comment.body {
        case .private:
            // TODO: 디자인이 확정되면 문구와 모양을 맞춘다.
            Text("비공개 댓글이에요")
                .typography(.caption1)
                .foregroundStyle(.textIconTertiary)
                .frame(maxWidth: .infinity, alignment: .leading)
        case let .visible(content):
            if let text = content.text {
                Text(text)
                    .typography(.caption1)
                    .foregroundStyle(.textIconPrimaryBk)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if !content.imageURLs.isEmpty {
                HStack(spacing: .s8) {
                    ForEach(content.imageURLs, id: \.self) { url in
                        self.photo(url)
                    }
                }
            }
        }
    }

    /// "댓글 달기" 문구. 아직 눌리지 않는다.
    private var replyLabel: some View {
        // TODO: 대댓글 작성 정책이 정해지면 버튼으로 바꾼다.
        Text("댓글 달기")
            .typography(.caption2, weight: .semibold)
            .foregroundStyle(.textIconSecondary)
            .accessibilityHidden(true)
    }

    /// 댓글에 붙은 사진 한 장.
    private func photo(_ url: URL) -> some View {
        RemoteImageView(url: url)
            .frame(width: Constants.photoSize, height: Constants.photoSize)
            .clipShape(.rect(cornerRadius: Radius.r8))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.r8)
                    .strokeBorder(Color.borderSubtleLight, lineWidth: Constants.borderWidth)
            }
    }

    /// 작성 시각. 예: "1시간 전", "방금 전".
    private var timeText: String {
        let createdAt = self.row.comment.createdAt
        guard createdAt.timeIntervalSinceNow < -Constants.justNowSeconds else { return "방금 전" }

        return createdAt.formatted(Date.RelativeFormatStyle(
            presentation: .numeric,
            unitsStyle: .wide,
            locale: Locale(identifier: "ko_KR")
        ))
    }
}

// MARK: - Constants

/// 댓글 줄의 Figma 값.
private enum Constants {

    static let replyIndent: CGFloat = 40
    static let moreTapSize: CGFloat = 32
    static let badgeSize = CGSize(width: 24, height: 16)
    static let badgeBorderWidth: CGFloat = 2
    static let badgeOverhang: CGFloat = 8
    static let photoSize: CGFloat = 72
    static let borderWidth: CGFloat = 1

    static let justNowSeconds: TimeInterval = 60
}

#Preview {
    ShouldIBuyCommentRowView(row: .init(
        comment: .init(
            id: 0,
            isMine: true,
            createdAt: .now.addingTimeInterval(-3600),
            visibility: .members,
            body: .visible(.init(
                author: .init(id: 0, nickname: "지우", imageURL: nil),
                isPostAuthor: false,
                authorGroups: [],
                authorVotedChoice: .notBuy,
                text: "지금 거 아직 멀쩡하면 좀 더 버텨보는 게 어때",
                imageURLs: []
            )),
            replies: []
        ),
        isReply: false,
        groupText: "우리의 절약방 외 1개",
        voteBadge: .notBuy
    ), onMore: {})
        .padding(.horizontal, .s16)
}
