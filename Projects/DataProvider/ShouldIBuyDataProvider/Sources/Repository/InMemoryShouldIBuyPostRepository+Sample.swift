import Foundation

import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyPostRepository.samplePosts

public extension InMemoryShouldIBuyPostRepository {

    /// 샘플 살까말까 여덟 개.
    static let samplePosts: [ShouldIBuyPost] = [
        ShouldIBuyPost(
            id: "post-0",
            author: ShouldIBuyPost.Author(
                id: "user-0",
                nickname: "홍길동",
                profileImageURL: imageURL(seed: "gildong", width: 120, height: 120)
            ),
            groupID: "group-0",
            groupName: "우리의 절약방",
            commentCount: 1,
            voteType: .choice(
                optionA: ShouldIBuyPost.Product(
                    imageURL: imageURL(seed: "headphone-white", width: 400, height: 460),
                    price: 389_000,
                    linkURL: URL(string: "https://shop.link/headphone-white")
                ),
                optionB: ShouldIBuyPost.Product(
                    imageURL: imageURL(seed: "headphone-black", width: 400, height: 460),
                    price: 459_000,
                    linkURL: URL(string: "https://shop.link/headphone-black")
                )
            ),
            title: "헤드폰 둘 중에 뭐가 나아?",
            content: "B가 7만 원 더 비싼데 그만한 값 할까?",
            voteStatus: VoteStatus(firstCount: 1, secondCount: 3)
        ),
        ShouldIBuyPost(
            id: "post-1",
            author: ShouldIBuyPost.Author(
                id: "user-1",
                nickname: "서연",
                profileImageURL: imageURL(seed: "seoyeon", width: 120, height: 120)
            ),
            groupID: "group-1",
            groupName: "자취생 모임",
            commentCount: 2,
            voteType: .single(ShouldIBuyPost.Product(
                imageURL: imageURL(seed: "headphone", width: 700, height: 400),
                price: 129_000,
                linkURL: URL(string: "https://shop.link/headphone-studio")
            )),
            title: "통학용 헤드폰 이거 질러도 돼?",
            content: "방학 때 알바비 모아둔 걸로 사려는데, 지금 쓰는 게 아직 멀쩡해서 고민이야. 통학이 왕복 세 시간이라 노이즈 캔슬링이 필요하긴 한데, 지금 건 오른쪽 소리가 가끔 끊겨.",
            voteStatus: VoteStatus(firstCount: 5, secondCount: 1, myChoice: .first)
        ),
        ShouldIBuyPost(
            id: "post-2",
            author: ShouldIBuyPost.Author(id: "user-2", nickname: "지우", profileImageURL: nil),
            groupID: "group-2",
            groupName: "디프만",
            commentCount: 0,
            voteType: .choice(
                optionA: ShouldIBuyPost.Product(
                    imageURL: imageURL(seed: "keyboard-a", width: 400, height: 460),
                    price: 159_000,
                    linkURL: URL(string: "https://shop.link/keyboard-a")
                ),
                optionB: ShouldIBuyPost.Product(imageURL: nil, price: 1_290_000)
            ),
            title: "키보드 둘 중에 뭐가 나아?",
            content: "회사용으로 하나 더 두고 싶어",
            voteStatus: VoteStatus(firstCount: 0, secondCount: 9)
        )
    ] + [
        ("민준", "group-1", "자취생 모임", "에어프라이어 새로 살까?", "지금 있는 건 너무 작아서 한 번에 조금밖에 못 돌려", 89000),
        ("하은", "group-6", "무지출 챌린지", "러닝화 두 개 중에 뭐가 나아?", "발볼이 넓어서 둘 다 신어 봤는데 고민돼", 139_000),
        ("도윤", "group-2", "디프만", "모니터 하나 더 살까?", "작업할 때 창을 계속 바꾸는 게 불편해", 249_000),
        ("서아", "group-8", "커피 줄이기", "캡슐 커피 머신 질러도 돼?", "카페값 아끼려면 사는 게 나을 것 같아", 179_000),
        ("지호", "group-7", "택시 끊기", "전동 킥보드 둘 중에 골라 줘", "출퇴근용인데 무게랑 배터리가 달라", 459_000)
    ]
        .enumerated()
        .map { index, item in
            let number = index + 3
            let isChoice = number.isMultiple(of: 2)
            return ShouldIBuyPost(
                id: "post-\(number)",
                author: ShouldIBuyPost.Author(
                    id: "user-\(number)",
                    nickname: item.0,
                    profileImageURL: imageURL(seed: "author\(number)", width: 120, height: 120)
                ),
                groupID: item.1,
                groupName: item.2,
                commentCount: number,
                voteType: isChoice
                    ? .choice(
                        optionA: ShouldIBuyPost.Product(
                            imageURL: imageURL(seed: "option-a\(number)", width: 400, height: 460),
                            price: item.5,
                            linkURL: URL(string: "https://shop.link/option-a\(number)")
                        ),
                        // B는 A보다 3만 원 비싸게 둔다.
                        optionB: ShouldIBuyPost.Product(
                            imageURL: imageURL(seed: "option-b\(number)", width: 400, height: 460),
                            price: item.5 + 30000,
                            linkURL: URL(string: "https://shop.link/option-b\(number)")
                        )
                    )
                    : .single(ShouldIBuyPost.Product(
                        imageURL: imageURL(seed: "product\(number)", width: 700, height: 400),
                        price: item.5,
                        linkURL: URL(string: "https://shop.link/product\(number)")
                    )),
                title: item.3,
                content: item.4,
                voteStatus: VoteStatus(firstCount: number, secondCount: 10 - number)
            )
        }
}

// MARK: - Private

private extension InMemoryShouldIBuyPostRepository {

    /// 아무 이미지나 돌려주는 예시 이미지 주소를 만든다.
    static func imageURL(seed: String, width: Int, height: Int) -> URL? {
        URL(string: "https://picsum.photos/seed/\(seed)/\(width)/\(height)")
    }
}
