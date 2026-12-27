import Foundation

import GroupDomain
import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuyRepository.sampleSummaries

public extension InMemoryShouldIBuyRepository {

    /// 샘플 살까말까 아홉 개. 내 글이 둘(ID 0, 8), 남의 글이 일곱이다.
    static let sampleSummaries: [ShouldIBuySummary] = [
        choiceSample(
            number: 0,
            title: "헤드폰 둘 중에 뭐가 나아?",
            content: "B가 7만 원 더 비싼데 그만한 값 할까?",
            optionA: product(
                id: sampleProductID(postID: 0, index: 0),
                price: 389_000,
                seed: "headphone-white",
                link: "headphone-white"
            ),
            optionB: product(
                id: sampleProductID(postID: 0, index: 1),
                price: 459_000,
                seed: "headphone-black",
                link: "headphone-black"
            ),
            counts: (1, 3),
            commentCount: 11
        ),
        singleSample(
            number: 1,
            title: "통학용 헤드폰 이거 질러도 돼?",
            content: "방학 때 알바비 모아둔 걸로 사려는데, 지금 쓰는 게 아직 멀쩡해서 고민이야. 통학이 왕복 세 시간이라 노이즈 캔슬링이 필요하긴 한데, 지금 건 오른쪽 소리가 가끔 끊겨.",
            product: product(
                id: sampleProductID(postID: 1, index: 0),
                price: 129_000,
                seed: "headphone",
                link: "headphone-studio",
                width: 700,
                height: 400
            ),
            counts: (5, 1),
            myChoice: .buy,
            commentCount: 6
        ),
        choiceSample(
            number: 2,
            title: "키보드 둘 중에 뭐가 나아?",
            content: "회사용으로 하나 더 두고 싶어",
            optionA: product(
                id: sampleProductID(postID: 2, index: 0),
                price: 159_000,
                seed: "keyboard-a",
                link: "keyboard-a"
            ),
            optionB: Vote.Product(id: sampleProductID(postID: 2, index: 1), price: 1_290_000, imageURLs: [], link: nil),
            counts: (0, 9),
            commentCount: 2
        )
    ] + [
        ("에어프라이어 새로 살까?", "지금 있는 건 너무 작아서 한 번에 조금밖에 못 돌려", 89000),
        ("러닝화 두 개 중에 뭐가 나아?", "발볼이 넓어서 둘 다 신어 봤는데 고민돼", 139_000),
        ("모니터 하나 더 살까?", "작업할 때 창을 계속 바꾸는 게 불편해", 249_000),
        ("캡슐 커피 머신 질러도 돼?", "카페값 아끼려면 사는 게 나을 것 같아", 179_000),
        ("전동 킥보드 둘 중에 골라 줘", "출퇴근용인데 무게랑 배터리가 달라", 459_000)
    ]
        .enumerated()
        .map { index, item in
            let number = index + 3
            guard number.isMultiple(of: 2) else {
                return singleSample(
                    number: number,
                    title: item.0,
                    content: item.1,
                    product: product(
                        id: sampleProductID(postID: number, index: 0),
                        price: item.2,
                        seed: "product\(number)",
                        link: "product\(number)",
                        width: 700,
                        height: 400
                    ),
                    counts: (number, 10 - number),
                    myChoice: nil,
                    commentCount: 2
                )
            }

            // B는 A보다 3만 원 비싸게 둔다.
            return choiceSample(
                number: number,
                title: item.0,
                content: item.1,
                optionA: product(
                    id: sampleProductID(postID: number, index: 0),
                    price: item.2,
                    seed: "option-a\(number)",
                    link: "option-a\(number)"
                ),
                optionB: product(
                    id: sampleProductID(postID: number, index: 1),
                    price: item.2 + 30000,
                    seed: "option-b\(number)",
                    link: "option-b\(number)"
                ),
                counts: (number, 10 - number),
                commentCount: 2
            )
        } + [
            singleSample(
                number: 8,
                title: "감귤 철 아닌가 귤 사서 먹을까?",
                content: "방학 때 알바비 모아둔 걸로 사려는데, 지금 있는 과일이 아직 남았어",
                product: product(
                    id: sampleProductID(postID: 8, index: 0),
                    price: 129_000,
                    seed: "tangerine",
                    link: "tangerine",
                    width: 700,
                    height: 525
                ),
                counts: (3, 1),
                myChoice: nil,
                commentCount: 0
            )
        ]
}

// MARK: - 샘플 값

extension InMemoryShouldIBuyRepository {

    /// 샘플 글마다 올린 그룹 중 내가 볼 수 있는 그룹. 그룹 ID는 그룹 저장소의 샘플과 맞춘다.
    static let sampleSharedGroups: [ShouldIBuy.ID: [GroupSummary]] = [
        0: [0, 1, 5], 1: [0, 1], 2: [2], 3: [1], 4: [6], 5: [2], 6: [8], 7: [7], 8: [0, 1]
    ]
        .mapValues { SampleMember.sharedGroups(postGroupIDs: $0) }

    /// 샘플 상품의 ID. 글끼리 겹치지 않는다. `index`는 A가 0, B가 1이고, 단품은 0이다.
    /// 예: 글 2의 B → `21`
    static func sampleProductID(postID: Int, index: Int) -> Vote.Product.ID {
        Int64(postID * 10 + index)
    }
}

// MARK: - Private

private extension InMemoryShouldIBuyRepository {

    /// 내가 올린 샘플 글의 ID.
    static let myPostIDs: Set<ShouldIBuy.ID> = [0, 8]

    /// 사, 사지마를 묻는 샘플을 만든다. `counts`는 (사, 사지마) 순서다.
    static func singleSample(
        number: Int,
        title: String,
        content: String,
        product: Vote.Product,
        counts: (Int, Int),
        myChoice: Vote.Choice?,
        commentCount: Int
    ) -> ShouldIBuySummary {
        self.sample(
            number: number,
            title: title,
            content: content,
            kind: .single(product),
            counts: [.buy: counts.0, .notBuy: counts.1],
            myChoice: myChoice,
            commentCount: commentCount
        )
    }

    /// 두 상품 중 하나를 고르는 샘플을 만든다. `counts`는 (A, B) 순서다.
    static func choiceSample(
        number: Int,
        title: String,
        content: String,
        optionA: Vote.Product,
        optionB: Vote.Product,
        counts: (Int, Int),
        commentCount: Int
    ) -> ShouldIBuySummary {
        self.sample(
            number: number,
            title: title,
            content: content,
            kind: .choice([optionA, optionB]),
            counts: [.product(optionA.id): counts.0, .product(optionB.id): counts.1],
            myChoice: nil,
            commentCount: commentCount
        )
    }

    /// 샘플 하나를 만든다. 마감은 지금부터 3시간 뒤다. 남의 글은 ID와 순번이 같은 샘플 사람이 쓴 것이다.
    static func sample(
        number: Int,
        title: String,
        content: String,
        kind: Vote.Kind,
        counts: [Vote.Choice: Int],
        myChoice: Vote.Choice?,
        commentCount: Int
    ) -> ShouldIBuySummary {
        let id = ShouldIBuy.ID(number)
        let isMine = self.myPostIDs.contains(id)

        return ShouldIBuySummary(
            shouldIBuy: ShouldIBuy(
                id: id,
                author: (isMine ? SampleMember.me : SampleMember.all[number]).profile,
                title: title,
                content: content,
                vote: Vote(kind: kind, counts: counts, closesAt: Date().addingTimeInterval(3 * 60 * 60), decision: nil)
            ),
            isMine: isMine,
            myChoice: myChoice,
            commentCount: commentCount
        )
    }

    /// 예시 이미지와 링크를 가진 상품을 만든다.
    static func product(
        id: Vote.Product.ID,
        price: Int,
        seed: String,
        link: String,
        width: Int = 400,
        height: Int = 460
    ) -> Vote.Product {
        Vote.Product(
            id: id,
            price: price,
            imageURLs: (1 ... 3).compactMap {
                URL(string: "https://picsum.photos/seed/\(seed)-\($0)/\(width)/\(height)")
            },
            link: URL(string: "https://shop.link/\(link)")
        )
    }
}
