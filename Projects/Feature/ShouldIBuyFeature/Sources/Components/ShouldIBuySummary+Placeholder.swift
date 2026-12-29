import Foundation

import ShouldIBuyDomain

public extension ShouldIBuySummary {

    /// 불러오는 동안 `skeleton()`으로 가려 자리만 보여 줄 단품 글. 투표 버튼이 회색이도록 표 없는 내 글로 둔다.
    static var placeholder: ShouldIBuySummary {
        ShouldIBuySummary(
            shouldIBuy: ShouldIBuy(
                id: 0,
                author: .init(id: 0, nickname: "닉네임", imageURL: nil),
                title: "불러오는 중인 고민의 제목",
                content: "불러오는 중인 고민의 본문이 들어갈 자리",
                vote: Vote(
                    kind: .single(.init(
                        id: 0,
                        price: 100_000,
                        imageURLs: ["placeholder:0", "placeholder:1"].compactMap { URL(string: $0) },
                        link: nil
                    )),
                    counts: [:],
                    closesAt: .distantFuture,
                    decision: nil
                )
            ),
            isMine: true,
            myChoice: nil,
            commentCount: 0
        )
    }
}
