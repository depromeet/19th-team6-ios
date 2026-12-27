import Foundation

// MARK: - VoteSubmission

/// 등록 시점에 확정한 질문과 상품, 공개 설정이다.
public struct VoteSubmission: Sendable {

    /// 작성자가 등록한 질문이다.
    public let title: String
    /// 공백과 줄바꿈만으로는 등록할 수 없는 필수 본문이다.
    public let content: String
    /// 투표 유형별로 등록할 상품이다.
    public let products: Products
    /// 등록할 그룹의 식별자와 커뮤니티 공개 여부를 담는다.
    public let audience: VoteAudience
    /// 등록 시각부터 적용할 투표 기간이다.
    public let duration: VoteDuration

    /// 비교 투표만 양쪽 상품에 사진이 필요하다.
    public init?(
        title: String,
        content: String,
        products: Products,
        audience: VoteAudience,
        duration: VoteDuration
    ) {
        guard title.contains(where: { !$0.isWhitespace }),
              content.contains(where: { !$0.isWhitespace }), title.count <= 30, content.count <= 200,
              !audience.ids.isEmpty, !audience.community else {
            return nil
        }
        if case let .comparison(a, b) = products {
            guard !a.photos.isEmpty, !b.photos.isEmpty else { return nil }
        }

        self.title = title
        self.content = content
        self.products = products
        self.audience = audience
        self.duration = duration
    }
}

// MARK: - 상품

public extension VoteSubmission {

    /// 단일 투표는 상품 하나, 비교 투표는 서로 다른 두 자리를 갖는다.
    enum Products: Sendable {

        case single(Product)
        case comparison(a: Product, b: Product)
    }

    /// 등록 전에 사진을 주소로 바꾸지 않은 상품이다.
    struct Product: Sendable {

        /// 대표 사진부터 선택 순서대로 보관한다.
        public let photos: [Data]
        /// 상품명을 생략하면 nil이다.
        public let name: String?
        /// 원 단위 상품 가격이다.
        public let price: Int
        /// 작성자가 첨부한 상품 주소다.
        public let link: URL?

        /// 가격이 없거나 사진 데이터가 비어 있으면 등록하지 않는다.
        public init?(photos: [Data], name: String?, price: Int, link: URL?) {
            guard (1 ... 99_999_999).contains(price), (name?.count ?? 0) <= 30,
                  photos.count <= 3, photos.allSatisfy({ (1 ... 10_485_760).contains($0.count) }) else { return nil }
            if let link {
                guard ["https", "http"].contains(link.scheme ?? ""), link.host != nil,
                      link.absoluteString.count <= 500 else { return nil }
            }

            self.photos = photos
            self.name = name
            self.price = price
            self.link = link
        }
    }
}
