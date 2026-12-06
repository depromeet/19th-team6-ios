import Foundation

import GroupDomain
import ShouldIBuyDomain

/// 프리뷰와 데모 앱에서 쓰는 더미 데이터.
enum SampleData {

    /// 가로 스크롤을 확인할 수 있게 열 개가 넘는 그룹.
    static let groups: [GroupSummary] = [
        "우리의 절약방", "자취생 모임", "디프만", "개거지방", "0원한 무도회",
        "점심값 지키기", "무지출 챌린지", "택시 끊기", "커피 줄이기", "월급 지킴이",
        "통장 요정", "티끌 모아"
    ]
        .enumerated()
        .map { index, name in
            GroupSummary(
                id: "group-\(index)",
                name: name,
                thumbnailURL: imageURL(seed: "group\(index)", width: 200, height: 200)
            )
        }

    /// 투표 중인 살까말까. A/B 투표 2개와 단품 투표 1개다. 카드 1개 데모는 첫 글(A/B)을 쓴다.
    /// 두 번째 글은 이미 사에 투표한 상태이고, 세 번째 글은 B로 쏠려 있어 최소 너비와 긴 가격을 확인할 수 있다.
    static let posts: [ShouldIBuyPost] = [
        ShouldIBuyPost(
            id: "post-0",
            author: ShouldIBuyPost.Author(
                nickname: "홍길동",
                profileImageURL: imageURL(seed: "gildong", width: 120, height: 120)
            ),
            groupName: "우리의 절약방",
            commentCount: 1,
            vote: .choice(
                optionA: ShouldIBuyPost.Product(
                    imageURL: imageURL(seed: "headphone-white", width: 400, height: 460),
                    price: 389_000
                ),
                optionB: ShouldIBuyPost.Product(
                    imageURL: imageURL(seed: "headphone-black", width: 400, height: 460),
                    price: 459_000
                )
            ),
            title: "헤드폰 둘 중에 뭐가 나아?",
            content: "B가 7만 원 더 비싼데 그만한 값 할까?",
            tally: VoteTally(leftCount: 1, rightCount: 3)
        ),
        ShouldIBuyPost(
            id: "post-1",
            author: ShouldIBuyPost.Author(
                nickname: "서연",
                profileImageURL: imageURL(seed: "seoyeon", width: 120, height: 120)
            ),
            groupName: "자취생 모임",
            commentCount: 2,
            vote: .single(ShouldIBuyPost.Product(
                imageURL: imageURL(seed: "headphone", width: 700, height: 400),
                price: 129_000
            )),
            title: "통학용 헤드폰 이거 질러도 돼?",
            content: "방학 때 알바비 모아둔 걸로 사려는데, 지금 쓰는 게 아직 멀쩡해",
            tally: VoteTally(leftCount: 5, rightCount: 1, myChoice: .left)
        ),
        ShouldIBuyPost(
            id: "post-2",
            author: ShouldIBuyPost.Author(nickname: "지우", profileImageURL: nil),
            groupName: "디프만",
            commentCount: 0,
            vote: .choice(
                optionA: ShouldIBuyPost.Product(imageURL: nil, price: 159_000),
                optionB: ShouldIBuyPost.Product(imageURL: nil, price: 1_290_000)
            ),
            title: "키보드 둘 중에 뭐가 나아?",
            content: "회사용으로 하나 더 두고 싶어",
            tally: VoteTally(leftCount: 0, rightCount: 9)
        )
    ]

    /// page control의 6개 이상 모양을 확인하는 글 여덟 개. 앞 세 개는 `posts`와 같다.
    static let eightPosts: [ShouldIBuyPost] = posts + [
        ("민준", "자취생 모임", "에어프라이어 새로 살까?", "지금 있는 건 너무 작아서 한 번에 조금밖에 못 돌려", 89000),
        ("하은", "무지출 챌린지", "러닝화 두 개 중에 뭐가 나아?", "발볼이 넓어서 둘 다 신어 봤는데 고민돼", 139_000),
        ("도윤", "디프만", "모니터 하나 더 살까?", "작업할 때 창을 계속 바꾸는 게 불편해", 249_000),
        ("서아", "커피 줄이기", "캡슐 커피 머신 질러도 돼?", "카페값 아끼려면 사는 게 나을 것 같아", 179_000),
        ("지호", "택시 끊기", "전동 킥보드 둘 중에 골라 줘", "출퇴근용인데 무게랑 배터리가 달라", 459_000)
    ]
        .enumerated()
        .map { index, item in
            let number = index + 3
            let isChoice = number.isMultiple(of: 2)
            return ShouldIBuyPost(
                id: "post-\(number)",
                author: ShouldIBuyPost.Author(
                    nickname: item.0,
                    profileImageURL: imageURL(seed: "author\(number)", width: 120, height: 120)
                ),
                groupName: item.1,
                commentCount: number,
                vote: isChoice
                    ? .choice(
                        optionA: ShouldIBuyPost.Product(
                            imageURL: imageURL(seed: "option-a\(number)", width: 400, height: 460),
                            price: item.4
                        ),
                        // B는 A보다 3만 원 비싸게 둔다.
                        optionB: ShouldIBuyPost.Product(
                            imageURL: imageURL(seed: "option-b\(number)", width: 400, height: 460),
                            price: item.4 + 30000
                        )
                    )
                    : .single(ShouldIBuyPost.Product(
                        imageURL: imageURL(seed: "product\(number)", width: 700, height: 400),
                        price: item.4
                    )),
                title: item.2,
                content: item.3,
                tally: VoteTally(leftCount: number, rightCount: 10 - number)
            )
        }

    /// 아무 이미지나 돌려주는 예시 이미지 주소를 만든다.
    private static func imageURL(seed: String, width: Int, height: Int) -> URL? {
        URL(string: "https://picsum.photos/seed/\(seed)/\(width)/\(height)")
    }
}
