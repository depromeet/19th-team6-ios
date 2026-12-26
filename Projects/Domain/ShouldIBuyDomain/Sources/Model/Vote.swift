import Foundation

// MARK: - Vote

/// 살까말까의 투표. 무엇을 묻는지, 지금까지의 득표, 마감과 결정을 담는다.
public struct Vote: Equatable, Sendable {

    /// 무엇을 묻는지. 올린 뒤로 바뀌지 않는다.
    public let kind: Kind

    /// 고른 쪽별 득표 수.
    public var counts: [Choice: Int]

    /// 마감 시각. 해당 값을 source로, 실제로 마감했는지의 여부를 결정한다 (아래 isClosed)
    public var closesAt: Date

    /// 작성자가 남긴 결정. 결정 전이면 `nil`.
    public var decision: Decision?

    /// 투표를 만든다.
    public init(kind: Kind, counts: [Choice: Int], closesAt: Date, decision: Decision?) {
        self.kind = kind
        self.counts = counts
        self.closesAt = closesAt
        self.decision = decision
    }

    /// 고른 쪽의 득표 수. 표가 없으면 0.
    public func count(for choice: Choice) -> Int {
        self.counts[choice, default: 0]
    }

    /// 지정한 시각에 투표가 끝났는지.
    public func isClosed(at now: Date) -> Bool {
        now >= self.closesAt
    }
}

// MARK: - Vote.Kind

public extension Vote {

    /// 투표가 묻는 것.
    enum Kind: Equatable, Sendable {

        /// 상품 하나를 두고 사, 사지마를 묻는다.
        case single(Product)

        /// 여러 상품 중 하나를 고르게 한다.
        case choice([Product])
    }
}

// MARK: - Vote.Product

public extension Vote {

    /// 투표에 올라온 상품. 글마다 작성자가 입력한다.
    struct Product: Identifiable, Equatable, Sendable {

        /// 상품 ID. 고른 상품과 산 상품을 가리킬 때 쓴다.
        public let id: String

        /// 가격(원).
        public let price: Int

        /// 작성자가 입력한 상품명.
        public let name: String?

        /// 상품 사진 주소. 보여 줄 순서대로이고, 없으면 빈 배열이다.
        public let imageURLs: [URL]

        /// 상품 링크.
        public let link: URL?

        /// 상품을 만든다.
        public init(id: String, price: Int, imageURLs: [URL], link: URL?, name: String? = nil) {
            self.id = id
            self.price = price
            self.name = name
            self.imageURLs = imageURLs
            self.link = link
        }
    }
}

// MARK: - Vote.Choice

public extension Vote {

    /// 투표에서 고른 쪽.
    enum Choice: Hashable, Sendable {

        /// 단품에서 산다.
        case buy

        /// 단품에서 사지 않는다.
        case notBuy

        /// 여러 상품 투표에서 고른 상품.
        case product(Product.ID)
    }
}

// MARK: - Vote.Decision

public extension Vote {

    /// 마감할 때 작성자가 남긴 결정과 한마디.
    struct Decision: Equatable, Sendable {

        /// 샀는지, 샀다면 무엇을 샀는지.
        public let outcome: Outcome

        /// 멤버들에게 남긴 한마디.
        public let message: String?

        /// 결정을 만든다.
        public init(outcome: Outcome, message: String?) {
            self.outcome = outcome
            self.message = message
        }
    }
}

// MARK: - Vote.Decision.Outcome

public extension Vote.Decision {

    /// 작성자가 실제로 한 일.
    enum Outcome: Equatable, Sendable {

        /// 샀다. 산 상품 ID. 단품이면 그 상품.
        case bought(Vote.Product.ID)

        /// 사지 않았다.
        case notBought
    }
}
