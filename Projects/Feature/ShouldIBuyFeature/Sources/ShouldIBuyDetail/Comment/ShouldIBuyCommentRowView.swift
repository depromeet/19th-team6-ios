import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyCommentRowView

/// 댓글 한 줄. 프로필, 투표 배지, 이름, 그룹, 시간, 내용, 사진을 보여 준다.
/// 더보기 버튼은 모양만 있고 눌리지 않는다.
struct ShouldIBuyCommentRowView: View {

    /// 보여 줄 댓글.
    let row: ShouldIBuyCommentRow

    /// 뷰 본문.
    var body: some View {
        HStack(alignment: .top, spacing: .s8) {
            self.avatar
            VStack(alignment: .leading, spacing: .s6) {
                self.meta
                self.content
            }
            IconView(.more, size: .s16)
                .foregroundStyle(.textIconTertiary)
        }
        .padding(.vertical, .s12)
    }

    // MARK: 프로필

    /// 프로필 이미지와 그 아래에 걸친 투표 배지.
    private var avatar: some View {
        RemoteImageView(url: self.row.author?.imageURL, placeholderIcon: .person)
            .frame(width: Constants.avatarSize, height: Constants.avatarSize)
            .clipShape(.circle)
            .overlay(alignment: .bottom) {
                if let badge = self.row.voteBadge {
                    self.badge(badge)
                        .offset(y: Constants.badgeOverhang)
                }
            }
    }

    /// 투표 배지. 흰 테두리를 두르고 프로필 아래에 걸친다.
    private func badge(_ badge: ShouldIBuyCommentRow.VoteBadge) -> some View {
        Group {
            switch badge {
            case .buy:
                IconView(.like, size: .s12)
                    .foregroundStyle(Color.brand600)
            case .notBuy:
                IconView(.dislike, size: .s12)
                    .foregroundStyle(Constants.notBuyColor)
            case let .option(index):
                Text(ShouldIBuyOptionTabs.letter(at: index))
                    .typography(.caption3, weight: .semibold)
                    .foregroundStyle(Color.brand600)
            }
        }
        .frame(width: Constants.badgeSize.width, height: Constants.badgeSize.height)
        .background(badge == .notBuy ? Constants.notBuyBackground : Color.brand50, in: .capsule)
        .padding(Constants.badgeBorderWidth)
        .background(Color.bgWt, in: .capsule)
    }

    // MARK: 본문

    /// 이름, 작성자 표시, 그룹, 시간, 멤버 공개 표시.
    private var meta: some View {
        HStack(spacing: .s6) {
            Text(self.row.author?.nickname ?? " ")
                .typography(.caption1, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
            if self.row.isWriter {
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

    /// 댓글 내용. 볼 수 없는 비공개 댓글이면 자리 표시만 보여 준다.
    @ViewBuilder
    private var content: some View {
        if self.row.comment.isPrivate {
            // TODO: 볼 수 없는 비공개 댓글의 문구와 모양은 디자인 확정 후 맞춘다.
            Text("비공개 댓글이에요")
                .typography(.caption1)
                .foregroundStyle(.textIconTertiary)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else if let content = self.row.comment.content {
            Text(content.text)
                .typography(.caption1)
                .foregroundStyle(.textIconPrimaryBk)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let imageURL = content.imageURL {
                self.photo(imageURL)
            }
        }
    }

    /// 댓글에 붙은 사진.
    private func photo(_ url: URL) -> some View {
        RemoteImageView(url: url)
            .frame(width: Constants.photoSize, height: Constants.photoSize)
            .clipShape(.rect(cornerRadius: Radius.r8))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.r8)
                    .strokeBorder(Color.borderSubtle, lineWidth: Constants.borderWidth)
            }
    }

    /// 작성 시각을 "1시간 전"처럼 보여 준다. 1분이 안 됐으면 "방금 전"이다.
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

// MARK: - Constant

/// 댓글 줄의 Figma 값.
private enum Constants {

    static let avatarSize: CGFloat = 32
    static let badgeSize = CGSize(width: 24, height: 16)
    static let badgeBorderWidth: CGFloat = 2
    static let badgeOverhang: CGFloat = 10
    static let photoSize: CGFloat = 72
    static let borderWidth: CGFloat = 1

    static let justNowSeconds: TimeInterval = 60

    /// Figma 변수가 없는 값: 사지마 배지의 빨강 #EA5455.
    static let notBuyColor = Color(red: 234 / 255, green: 84 / 255, blue: 85 / 255)

    /// Figma 변수가 없는 값: 사지마 배지의 옅은 빨강 배경.
    static let notBuyBackground = Color(red: 253 / 255, green: 236 / 255, blue: 236 / 255)
}

#Preview {
    ShouldIBuyCommentRowView(row: .init(
        comment: .init(
            id: "c",
            authorID: "u",
            shouldIBuyID: "p",
            createdAt: .now.addingTimeInterval(-3600),
            content: .init(text: "지금 거 아직 멀쩡하면 좀 더 버텨보는 게 어때", imageURL: nil),
            authorVotedChoice: .notBuy,
            visibility: .members,
            isPrivate: false
        ),
        author: nil,
        groupText: "우리의 절약방 외 1개",
        isWriter: false,
        voteBadge: .notBuy
    ))
    .padding(.horizontal, .s16)
}
