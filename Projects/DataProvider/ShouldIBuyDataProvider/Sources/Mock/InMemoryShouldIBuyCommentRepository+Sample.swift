import Foundation

import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyCommentRepository.sampleComments

public extension InMemoryShouldIBuyCommentRepository {

    /// 살까말까별 샘플 댓글.
    static let sampleComments: [ShouldIBuy.ID: [ShouldIBuyComment]] = [0: choiceComments, 1: singleComments]
        .merging(otherComments) { current, _ in current }
}

// MARK: - Private

private extension InMemoryShouldIBuyCommentRepository {

    /// 글 0(A/B)의 댓글. 여러 모양의 대댓글이 있다.
    static var choiceComments: [ShouldIBuyComment] {
        let optionA = Vote.Choice.product(InMemoryShouldIBuyRepository.sampleProductID(postID: 0, index: 0))
        let optionB = Vote.Choice.product(InMemoryShouldIBuyRepository.sampleProductID(postID: 0, index: 1))
        return [
            comment(0, 0, 2, "A가 디자인은 훨씬 예쁘데", 60, optionA, replies: [
                comment(0, 1, 0, "B가 배터리는 두 배래", 50, nil)
            ]),
            comment(0, 2, 3, "통학 길면 무조건 배터리지. B!", 30, optionB, replies: [
                comment(0, 6, 6, "맞아 나도 배터리 때문에 B 샀어", 25, optionB, photoCount: 1),
                comment(0, 7, 5, nil, 22, nil, visibility: .members, isPrivate: true),
                comment(0, 8, 2, "그래도 A가 예쁘잖아", 20, optionA)
            ]),
            comment(0, 3, 6, "B 쓰는 중인데 만족해", 21, optionB, photoCount: 1),
            comment(0, 4, 4, "A도 다음 달에 할인한대", 12, optionA),
            comment(0, 5, 5, "B 이번 주까지 쿠폰 있대ㅋㅋ", 3, optionB, visibility: .members, isPrivate: true),
            comment(0, 9, 0, "다들 고마워! 한 번 더 생각해 볼게", 2, nil, replies: [
                comment(0, 10, 3, "결정하면 알려줘!", 1, optionB)
            ])
        ]
    }

    /// 글 1(단품)의 댓글.
    static var singleComments: [ShouldIBuyComment] {
        [
            comment(1, 0, 2, "지금 거 아직 멀쩡하면 좀 더 버텨보는 게 어때", 60, .notBuy, replies: [
                comment(1, 5, 1, "근데 지하철에서 노래가 하나도 안 들려ㅠ", 50, nil)
            ]),
            comment(1, 1, 3, "통학 왕복 세 시간이면 노캔은 필수지", 30, .buy),
            comment(1, 2, 6, "나 이거 써봤는데 착용감 진짜 좋아", 21, .buy, photoCount: 1),
            comment(1, 3, 4, "다음 달에 더 싸질 수도 있어", 12, .notBuy),
            comment(1, 4, 5, "할인 이번 주까지면 사는 게 맞는 듯ㅋㅋ", 3, .buy, visibility: .members)
        ]
    }

    /// 나머지 글(2 ~ 7)의 댓글. 글마다 두 개씩.
    static var otherComments: [ShouldIBuy.ID: [ShouldIBuyComment]] {
        Dictionary(uniqueKeysWithValues: (2 ... 7).map { number in
            (ShouldIBuy.ID(number), [
                comment(number, 0, (number + 1) % 8, "나는 사는 쪽에 한 표!", 40, nil),
                comment(number, 1, (number + 2) % 8, "조금 더 고민해 봐도 좋을 것 같아", 10, nil)
            ])
        })
    }

    /// 댓글 하나를 만든다. `member`는 `SampleMember.all`의 순서이고, `minutesAgo`분 전에 올린 것으로 한다.
    /// `isPrivate`이면 내가 볼 수 없는 댓글이라, 서버처럼 작성자와 내용을 비운다.
    static func comment(
        _ postID: Int,
        _ index: Int,
        _ member: Int,
        _ text: String?,
        _ minutesAgo: Int,
        _ votedChoice: Vote.Choice?,
        photoCount: Int = 0,
        visibility: ShouldIBuyComment.Visibility = .everyone,
        isPrivate: Bool = false,
        replies: [ShouldIBuyComment] = []
    ) -> ShouldIBuyComment {
        let author = SampleMember.all[member]
        let shouldIBuyID = ShouldIBuy.ID(postID)
        let post = InMemoryShouldIBuyRepository.sampleSummaries.first { $0.shouldIBuy.id == shouldIBuyID }
        let content = ShouldIBuyComment.Content(
            author: author.profile,
            isPostAuthor: author.profile.id == post?.shouldIBuy.author.id,
            authorGroups: author.groups(in: InMemoryShouldIBuyRepository.sampleSharedGroups[shouldIBuyID] ?? []),
            authorVotedChoice: votedChoice,
            text: text,
            imageURLs: (0 ..< photoCount).compactMap {
                URL(string: "https://picsum.photos/seed/post-\(postID)-photo-\(index)-\($0)/200/200")
            }
        )
        return ShouldIBuyComment(
            id: Int64(postID * 100 + index),
            isMine: author.profile.id == SampleMember.me.profile.id,
            createdAt: Date().addingTimeInterval(-Double(minutesAgo) * 60),
            visibility: visibility,
            body: isPrivate ? .private : .visible(content),
            replies: replies
        )
    }
}
