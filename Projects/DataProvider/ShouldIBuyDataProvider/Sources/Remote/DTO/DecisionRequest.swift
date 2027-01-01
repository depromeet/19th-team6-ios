import ShouldIBuyDomain

// MARK: - DecisionOutcome

/// 작성자의 결정을 서버가 부르는 이름. 결정을 보낼 때와 받을 때 같이 쓴다.
enum DecisionOutcome: String, Codable, Sendable {

    /// 샀다.
    case bought = "BOUGHT"

    /// 사지 않았다.
    case notBought = "NOT_BOUGHT"
}

// MARK: - DecisionRequest

/// `POST /api/v1/should-i-buys/{id}/decision`의 바디.
struct DecisionRequest: Encodable, Sendable {

    /// 샀는지.
    let outcome: DecisionOutcome

    /// 산 상품 ID. 사지 않았으면 `nil`이고, 보내지 않는다.
    let productId: Int64?

    /// 멤버들에게 남기는 한마디. 없으면 `nil`이고, 보내지 않는다.
    let message: String?

    /// 도메인의 결정으로 만든다.
    init(decision: Vote.Decision) {
        switch decision.outcome {
        case let .bought(productID):
            self.outcome = .bought
            self.productId = productID
        case .notBought:
            self.outcome = .notBought
            self.productId = nil
        }
        self.message = decision.message
    }
}
