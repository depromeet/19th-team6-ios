import ShouldIBuyDomain

// MARK: - VoteChoiceType

/// 투표에서 고른 쪽을 서버가 부르는 이름. 투표를 보낼 때와 받을 때 같이 쓴다.
enum VoteChoiceType: String, Codable, Sendable {

    /// 산다. 살까 말까에서 쓴다.
    case buy = "BUY"

    /// 사지 않는다. 살까 말까에서 쓴다.
    case notBuy = "NOT_BUY"

    /// 상품 하나를 고른다. 뭐 살까에서 쓴다.
    case product = "PRODUCT"
}

// MARK: - VoteRequest

/// `PUT /api/v1/should-i-buys/{id}/vote`의 바디.
struct VoteRequest: Encodable, Sendable {

    /// 고른 쪽.
    let type: VoteChoiceType

    /// 고른 상품 ID. 상품을 고른 게 아니면 `nil`이고, 보내지 않는다.
    let productId: Int64?

    /// 도메인의 선택지로 만든다.
    init(choice: Vote.Choice) {
        switch choice {
        case .buy:
            self.type = .buy
            self.productId = nil
        case .notBuy:
            self.type = .notBuy
            self.productId = nil
        case let .product(id):
            self.type = .product
            self.productId = id
        }
    }
}

// MARK: - VoteChoiceResponse

/// 서버가 주는 누군가의 투표. 글의 내 투표와, 댓글 작성자가 작성 당시 고른 쪽에 쓴다.
struct VoteChoiceResponse: Decodable, Sendable {

    /// 고른 쪽.
    let type: VoteChoiceType

    /// 고른 상품 ID. 상품을 고른 게 아니면 `nil`이다.
    let productId: Int64?
}

// MARK: - 도메인 변환

extension VoteChoiceResponse {

    /// 도메인의 선택지로 바꾼다. 상품을 골랐는데 상품 ID가 없으면 오류를 던진다.
    func toDomain() throws -> Vote.Choice {
        switch self.type {
        case .buy:
            return .buy
        case .notBuy:
            return .notBuy
        case .product:
            guard let productID = self.productId else {
                throw ShouldIBuyRemoteError.missingValue(field: "productId")
            }

            return .product(productID)
        }
    }
}
