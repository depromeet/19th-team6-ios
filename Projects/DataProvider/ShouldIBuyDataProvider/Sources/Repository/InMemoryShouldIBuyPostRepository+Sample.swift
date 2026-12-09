import Foundation

import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyPostRepository.samplePosts

public extension InMemoryShouldIBuyPostRepository {

    /// 시연 시나리오의 투표중 살까말까 네 개. 그룹 홈 덱 순서대로 둔다.
    static let samplePosts: [ShouldIBuyPost] = [
        ShouldIBuyPost(
            id: "post-headphone",
            author: ShouldIBuyPost.Author(
                id: "user-seoyeon",
                nickname: "서연",
                profileImageURL: sampleImageURL("profile-seoyeon")
            ),
            groupID: "group-0",
            groupName: "우리의 절약방",
            commentCount: 2,
            voteType: .single(ShouldIBuyPost.Product(
                imageURL: sampleImageURL("product-headphone-black"),
                price: 129_000,
                link: "shop.link/headphone-studio"
            )),
            title: "통학용 헤드폰 이거 질러도 돼?",
            content: "방학 때 알바비 모아둔 걸로 사려는데, 지금 쓰는 게 아직 멀쩡해",
            voteStatus: VoteStatus(firstCount: 2, secondCount: 1)
        ),
        ShouldIBuyPost(
            id: "post-headphone-ab",
            author: ShouldIBuyPost.Author(
                id: "user-yunjae",
                nickname: "윤재",
                profileImageURL: sampleImageURL("profile-yunjae")
            ),
            groupID: "group-0",
            groupName: "우리의 절약방",
            commentCount: 1,
            voteType: .choice(
                optionA: ShouldIBuyPost.Product(
                    imageURL: sampleImageURL("product-headphone-gray"),
                    price: 389_000,
                    link: "shop.link/headphone-white"
                ),
                optionB: ShouldIBuyPost.Product(
                    imageURL: sampleImageURL("product-headphone-black"),
                    price: 459_000,
                    link: "shop.link/headphone-black"
                )
            ),
            title: "헤드폰 둘 중에 뭐가 나아?",
            content: "B가 7만 원 더 비싼데 그만한 값 할까?",
            voteStatus: VoteStatus(firstCount: 1, secondCount: 2)
        ),
        ShouldIBuyPost(
            id: "post-airfryer",
            author: ShouldIBuyPost.Author(
                id: "user-chaeyeon",
                nickname: "채연",
                profileImageURL: sampleImageURL("profile-chaeyeon")
            ),
            groupID: "group-1",
            groupName: "자취생 모임",
            commentCount: 0,
            voteType: .single(ShouldIBuyPost.Product(imageURL: nil, price: 89_000)),
            title: "에어프라이어 살까?",
            content: "자취하면서 배달을 너무 많이 시켜서 요리 좀 해 보려고",
            voteStatus: VoteStatus(firstCount: 1, secondCount: 0)
        ),
        ShouldIBuyPost(
            id: "post-switch",
            author: ShouldIBuyPost.Author(
                id: "user-me",
                nickname: "뭉치",
                profileImageURL: sampleImageURL("profile-me")
            ),
            groupID: "group-0",
            groupName: "우리의 절약방 외 1곳",
            commentCount: 3,
            // 피그마에 스위치 사진이 없어 사진 없이 둔다.
            voteType: .single(ShouldIBuyPost.Product(
                imageURL: nil,
                price: 498_000,
                link: "shop.link/nintendo-switch-2"
            )),
            title: "닌텐도 스위치 2 살까?",
            content: "이번 달 목표 지키면 나한테 주는 선물로 사고 싶어",
            voteStatus: VoteStatus(firstCount: 4, secondCount: 2),
            isMine: true
        ),
    ]
}

// MARK: - Private

private extension InMemoryShouldIBuyPostRepository {

    /// 번들에 넣은 피그마 샘플 사진의 파일 주소.
    static func sampleImageURL(_ name: String) -> URL? {
        Bundle.module.url(forResource: name, withExtension: "jpg", subdirectory: "SampleImages")
            ?? Bundle.module.url(forResource: name, withExtension: "jpg")
    }
}
