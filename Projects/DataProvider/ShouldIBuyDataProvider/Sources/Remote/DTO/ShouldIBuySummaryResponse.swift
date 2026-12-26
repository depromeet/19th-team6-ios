import Foundation

import ShouldIBuyDomain

// MARK: - ShouldIBuySummaryResponse

/// 서버가 주는 살까말까 글 하나. 쓰는 필드만 읽는다.
struct ShouldIBuySummaryResponse: Decodable, Sendable {

    /// 글 ID.
    let id: Int64

    /// 무엇을 묻는 글인지.
    let type: Kind

    /// 제목.
    let title: String

    /// 이유. 작성자가 쓰지 않았으면 `nil`이다.
    let content: String?

    /// 작성자.
    let author: ShouldIBuyAuthorResponse

    /// 상품. 살까 말까는 하나, 뭐 살까는 A, B 순서로 여러 개다.
    let products: [ShouldIBuyProductResponse]

    /// '사' 득표 수. 살까 말까에서만 쓴다.
    let buyCount: Int

    /// '사지마' 득표 수. 살까 말까에서만 쓴다.
    let notBuyCount: Int

    /// 내 투표. 투표 전이면 `nil`이다.
    let myChoice: VoteChoiceResponse?

    /// 내가 쓴 글인지.
    let isMine: Bool

    /// 마감 시각. 한국 시간이고 시간대 표시가 없다. 예: `"2026-12-20T04:48:05"`.
    let closesAt: String

    /// 답글까지 센 댓글 수.
    let commentCount: Int

    /// 작성자의 결정. 결정 전이면 `nil`이다.
    let decision: DecisionOutcome?

    /// 산 상품 ID. 샀을 때만 있다.
    let purchasedProductId: Int64?

    /// 결정할 때 남긴 한마디. 남기지 않았으면 `nil`이다.
    let closingMessage: String?
}

// MARK: - ShouldIBuySummaryResponse.Kind

extension ShouldIBuySummaryResponse {

    /// 글의 유형.
    enum Kind: String, Decodable, Sendable {

        /// 상품 하나를 살지 말지 묻는다.
        case buyOrNot = "BUY_OR_NOT"

        /// 여러 상품 중 무엇을 살지 묻는다.
        case choice = "CHOICE"
    }
}

// MARK: - ShouldIBuyProductResponse

/// 글에 올라온 상품. 쓰는 필드만 읽는다.
struct ShouldIBuyProductResponse: Decodable, Sendable {

    /// 상품 ID.
    let id: Int64

    /// 가격(원).
    let price: Int

    /// 상품 링크. 없으면 `nil`이다.
    let linkUrl: URL?

    /// 사진 주소. 보여 줄 순서대로다.
    let imageUrls: [URL]

    /// 이 상품의 득표 수. 뭐 살까에서만 쓴다.
    let voteCount: Int
}

// MARK: - 도메인 변환

extension ShouldIBuySummaryResponse {

    /// 내가 보는 살까말까로 바꾼다.
    func toDomain() throws -> ShouldIBuySummary {
        try ShouldIBuySummary(
            shouldIBuy: ShouldIBuy(
                id: self.id,
                author: self.author.toDomain(),
                title: self.title,
                content: self.content,
                vote: Vote(
                    kind: self.voteKind(),
                    counts: self.voteCounts,
                    closesAt: ServerDateTime.date(from: self.closesAt),
                    decision: self.voteDecision()
                )
            ),
            isMine: self.isMine,
            myChoice: self.myChoice?.toDomain(),
            commentCount: self.commentCount
        )
    }

    /// 무엇을 묻는 투표인지. 살까 말까인데 상품이 없으면 오류를 던진다.
    private func voteKind() throws -> Vote.Kind {
        let products = self.products.map { $0.toDomain() }

        switch self.type {
        case .buyOrNot:
            guard let product = products.first else {
                throw ShouldIBuyRemoteError.missingValue(field: "products")
            }

            return .single(product)
        case .choice:
            return .choice(products)
        }
    }

    /// 고른 쪽별 득표 수. 살까 말까는 글에서, 뭐 살까는 상품마다 읽는다.
    private var voteCounts: [Vote.Choice: Int] {
        switch self.type {
        case .buyOrNot:
            [.buy: self.buyCount, .notBuy: self.notBuyCount]
        case .choice:
            self.products.reduce(into: [:]) { $0[.product($1.id)] = $1.voteCount }
        }
    }

    /// 작성자의 결정. 결정 전이면 `nil`이다. 샀는데 산 상품 ID가 없으면 오류를 던진다.
    private func voteDecision() throws -> Vote.Decision? {
        switch self.decision {
        case .bought:
            guard let productID = self.purchasedProductId else {
                throw ShouldIBuyRemoteError.missingValue(field: "purchasedProductId")
            }

            return Vote.Decision(outcome: .bought(productID), message: self.closingMessage)
        case .notBought:
            return Vote.Decision(outcome: .notBought, message: self.closingMessage)
        case nil:
            return nil
        }
    }
}

private extension ShouldIBuyProductResponse {

    /// 투표에 올라온 상품으로 바꾼다.
    func toDomain() -> Vote.Product {
        Vote.Product(id: self.id, price: self.price, imageURLs: self.imageUrls, link: self.linkUrl)
    }
}
