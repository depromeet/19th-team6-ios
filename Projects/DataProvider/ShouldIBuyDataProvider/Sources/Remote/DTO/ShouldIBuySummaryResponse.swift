import Foundation

import ShouldIBuyDomain

/// 작성 응답과 내 고민 목록에서 같은 상품과 글을 읽는다.
struct ShouldIBuySummaryResponse: Decodable, Sendable {

    struct Author: Decodable {

        let memberId: Int64
    }

    struct Product: Decodable {

        let id: Int64
        let name: String?
        let price: Int
        let linkUrl: URL?
        let imageUrls: [URL]
        let voteCount: Int?

        var value: Vote.Product {
            Vote.Product(id: String(self.id), price: self.price, imageURLs: self.imageUrls,
                         link: self.linkUrl, name: self.name)
        }
    }

    let id: Int64
    let author: Author
    let type: String
    let title: String
    let content: String?
    let closesAt: String
    let products: [Product]
    let buyCount: Int?
    let notBuyCount: Int?
    let commentCount: Int
    let isMine: Bool

    func toDomain() throws -> ShouldIBuySummary {
        try ShouldIBuySummary(shouldIBuy: self.post(), isMine: self.isMine,
                              myChoice: nil, commentCount: self.commentCount)
    }

    func post(submission: VoteSubmission? = nil) throws -> ShouldIBuy {
        let items = self.products.map(\.value)
        let kind: Vote.Kind
        let counts: [Vote.Choice: Int]
        switch self.type {
        case "BUY_OR_NOT" where items.count == 1:
            kind = .single(items[0])
            counts = [.buy: self.buyCount ?? 0, .notBuy: self.notBuyCount ?? 0]
        case "CHOICE" where items.count == 2:
            kind = .choice(items)
            counts = self.products.reduce(into: [:]) { $0[.product(String($1.id))] = $1.voteCount ?? 0 }
        default: throw URLError(.cannotParseResponse)
        }
        let closesAt = try ServerDateTime.date(from: self.closesAt)
        return ShouldIBuy(
            id: String(self.id), authorID: String(self.author.memberId),
            audience: submission?.audience ?? VoteAudience(),
            createdAt: submission.map { closesAt.addingTimeInterval(-Double($0.duration.rawValue) * 3600) },
            title: self.title, content: self.content ?? "",
            vote: Vote(kind: kind, counts: counts, closesAt: closesAt, decision: nil)
        )
    }
}
