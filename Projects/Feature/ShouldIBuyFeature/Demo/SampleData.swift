import Foundation

import ShouldIBuyDomain

/// 데모 앱에서 쓰는 더미 글.
enum SampleData {

    /// 단품 투표. 아직 투표하지 않았다.
    static let single = ShouldIBuyPost(
        id: "post-single",
        author: ShouldIBuyPost.Author(
            id: "author-서연",
            nickname: "서연",
            profileImageURL: imageURL(seed: "seoyeon", width: 120, height: 120)
        ),
        groupID: "group-우리의 절약방",
        groupName: "우리의 절약방",
        commentCount: 5,
        voteType: .single(ShouldIBuyPost.Product(
            imageURL: imageURL(seed: "headphone", width: 804, height: 720),
            price: 129_000,
            linkURL: URL(string: "https://shop.link/headphone-studio")
        )),
        title: "통학용 헤드폰 이거 질러도 돼?",
        content: "방학 때 알바비 모아둔 걸로 사려는데, 지금 쓰는 게 아직 멀쩡해서 고민이야. 통학이 왕복 세 시간이라 노이즈 캔슬링이 필요하긴 한데, 지금 건 오른쪽 소리가 가끔 끊겨.",
        voteStatus: VoteStatus(firstCount: 4, secondCount: 2)
    )

    /// A/B 투표. 아직 투표하지 않았다.
    static let choice = ShouldIBuyPost(
        id: "post-choice",
        author: ShouldIBuyPost.Author(
            id: "author-휘주",
            nickname: "휘주",
            profileImageURL: imageURL(seed: "hwiju", width: 120, height: 120)
        ),
        groupID: "group-우리의 절약방",
        groupName: "우리의 절약방",
        commentCount: 3,
        voteType: .choice(
            optionA: ShouldIBuyPost.Product(
                imageURL: imageURL(seed: "headphone-white", width: 400, height: 720),
                price: 389_000,
                linkURL: URL(string: "https://shop.link/headphone-white")
            ),
            optionB: ShouldIBuyPost.Product(
                imageURL: imageURL(seed: "headphone-black", width: 400, height: 720),
                price: 459_000,
                linkURL: URL(string: "https://shop.link/headphone-black")
            )
        ),
        title: "같은 헤드폰인데 무슨 색이 나아?",
        content: "B가 7만 원 더 비싼데\n그만한 값 할까?",
        voteStatus: VoteStatus(firstCount: 1, secondCount: 3)
    )

    /// 단품 투표. 이미 사에 투표했다. 그래도 투표 버튼은 투표 전 모양이어야 한다.
    static let votedSingle = ShouldIBuyPost(
        id: "post-voted-single",
        author: single.author,
        groupID: single.groupID,
        groupName: single.groupName,
        commentCount: 2,
        voteType: single.voteType,
        title: "이미 투표한 단품 글",
        content: "내 선택이 있어도 투표 버튼은 투표 전 모양으로 보인다.",
        voteStatus: VoteStatus(firstCount: 5, secondCount: 1, myChoice: .first)
    )

    /// A/B 투표. A 상품에만 링크가 있고, 이미지가 없는 선택지가 있다.
    static let choiceWithoutLink = ShouldIBuyPost(
        id: "post-choice-without-link",
        author: ShouldIBuyPost.Author(id: "author-지우", nickname: "지우", profileImageURL: nil),
        groupID: "group-디프만",
        groupName: "디프만",
        commentCount: 0,
        voteType: .choice(
            optionA: ShouldIBuyPost.Product(
                imageURL: imageURL(seed: "keyboard-a", width: 400, height: 720),
                price: 159_000,
                linkURL: URL(string: "https://shop.link/keyboard-a")
            ),
            optionB: ShouldIBuyPost.Product(imageURL: nil, price: 1_290_000)
        ),
        title: "키보드 둘 중에 뭐가 나아?",
        content: "B는 링크도 이미지도 아직 없어서 링크 칸이 숨겨지고 기본 이미지가 보인다.",
        voteStatus: VoteStatus(firstCount: 0, secondCount: 9)
    )

    /// 단품 투표. 본문이 길어 화면이 스크롤되고 투표 줄은 아래에 고정되는지 확인한다.
    static let longContent = ShouldIBuyPost(
        id: "post-long-content",
        author: single.author,
        groupID: single.groupID,
        groupName: single.groupName,
        commentCount: 12,
        voteType: single.voteType,
        title: "본문이 아주 긴 글",
        content: Array(repeating: "본문이 길면 화면 전체가 스크롤되고, 투표 버튼 줄은 화면 아래에 그대로 고정된다.", count: 12)
            .joined(separator: "\n\n"),
        voteStatus: VoteStatus(firstCount: 3, secondCount: 3)
    )

    /// 저장소에 넣어 둘 글 전체.
    static let posts = [single, choice, votedSingle, choiceWithoutLink, longContent]

    /// 아무 이미지나 돌려주는 예시 이미지 주소를 만든다.
    private static func imageURL(seed: String, width: Int, height: Int) -> URL? {
        URL(string: "https://picsum.photos/seed/\(seed)/\(width)/\(height)")
    }
}
