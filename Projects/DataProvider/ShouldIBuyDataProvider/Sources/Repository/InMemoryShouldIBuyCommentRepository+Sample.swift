import Foundation

import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyCommentRepository.sampleComments

public extension InMemoryShouldIBuyCommentRepository {

    /// 샘플 댓글. `post-0`(A/B)과 `post-1`(단품)은 Figma와 같은 여섯 개이고, 나머지 글은 간단한 댓글이다.
    static let sampleComments: [ShouldIBuyComment] = choiceComments + singleComments + otherComments
}

// MARK: - Private

private extension InMemoryShouldIBuyCommentRepository {

    /// `post-0`(A/B)의 댓글.
    static var choiceComments: [ShouldIBuyComment] {
        let optionA = Vote.Choice.product("post-0-a")
        let optionB = Vote.Choice.product("post-0-b")
        return [
            comment("post-0", 0, 2, "A가 디자인은 훨씬 예쁘데", 60, optionA),
            comment("post-0", 1, 0, "B가 배터리는 두 배래", 50, nil),
            comment("post-0", 2, 3, "통학 길면 무조건 배터리지. B!", 30, optionB),
            comment("post-0", 3, 6, "B 쓰는 중인데 만족해", 21, optionB, photos: true),
            comment("post-0", 4, 4, "A도 다음 달에 할인한대", 12, optionA),
            comment("post-0", 5, 5, "B 이번 주까지 쿠폰 있대ㅋㅋ", 3, optionB, visibility: .members, isPrivate: true)
        ]
    }

    /// `post-1`(단품)의 댓글.
    static var singleComments: [ShouldIBuyComment] {
        [
            comment("post-1", 0, 2, "지금 거 아직 멀쩡하면 좀 더 버텨보는 게 어때", 60, .notBuy),
            comment("post-1", 1, 3, "통학 왕복 세 시간이면 노캔은 필수지", 30, .buy),
            comment("post-1", 2, 6, "나 이거 써봤는데 착용감 진짜 좋아", 21, .buy, photos: true),
            comment("post-1", 3, 4, "다음 달에 더 싸질 수도 있어", 12, .notBuy),
            comment("post-1", 4, 5, "할인 이번 주까지면 사는 게 맞는 듯ㅋㅋ", 3, .buy, visibility: .members),
            comment("post-1", 5, 1, "다들 고마워! 한 번 더 생각해 볼게", 1, nil)
        ]
    }

    /// 나머지 글(`post-2` ~ `post-7`)의 댓글. 글마다 두 개씩.
    static var otherComments: [ShouldIBuyComment] {
        (2 ... 7).flatMap { number in
            [
                comment("post-\(number)", 0, (number + 1) % 8, "나는 사는 쪽에 한 표!", 40, nil),
                comment("post-\(number)", 1, (number + 2) % 8, "조금 더 고민해 봐도 좋을 것 같아", 10, nil)
            ]
        }
    }

    /// 댓글 하나를 만든다. `member`는 `SampleMember.all`의 순서이고, `minutesAgo`분 전에 올린 것으로 한다.
    /// `isPrivate`이면 내가 볼 수 없는 댓글이라, 서버처럼 작성자, 그룹, 투표, 내용을 비운다.
    static func comment(
        _ shouldIBuyID: ShouldIBuy.ID,
        _ index: Int,
        _ member: Int,
        _ text: String,
        _ minutesAgo: Int,
        _ votedChoice: Vote.Choice?,
        photos: Bool = false,
        visibility: ShouldIBuyComment.Visibility = .everyone,
        isPrivate: Bool = false
    ) -> ShouldIBuyComment {
        let author = SampleMember.all[member]
        let post = InMemoryShouldIBuyRepository.sampleSummaries.first { $0.shouldIBuy.id == shouldIBuyID }
        let imageURL = photos
            ? URL(string: "https://picsum.photos/seed/\(shouldIBuyID)-photo-\(index)/200/200")
            : nil
        return ShouldIBuyComment(
            id: "\(shouldIBuyID)-comment-\(index)",
            author: isPrivate ? nil : author.profile,
            isPostAuthor: author.profile.id == post?.shouldIBuy.author.id,
            authorGroups: isPrivate ? [] : author.groups(
                in: post?.shouldIBuy.groupIDs ?? [],
                isMyPost: post?.isMine ?? false
            ),
            isMine: author.profile.id == SampleMember.me.profile.id,
            shouldIBuyID: shouldIBuyID,
            createdAt: Date().addingTimeInterval(-Double(minutesAgo) * 60),
            content: isPrivate ? nil : .init(text: text, imageURL: imageURL),
            authorVotedChoice: isPrivate ? nil : votedChoice,
            visibility: visibility,
            isPrivate: isPrivate
        )
    }
}
