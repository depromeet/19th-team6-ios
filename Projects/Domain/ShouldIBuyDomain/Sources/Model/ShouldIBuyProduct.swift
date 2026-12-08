import Foundation

// MARK: - ShouldIBuyProduct

/// 구매 고민 투표에 첨부할 상품 정보입니다.
public struct ShouldIBuyProduct {

    /// 원 단위 상품 가격입니다.
    public let priceInWon: Int?

    /// 첨부한 상품 링크입니다.
    public let productURL: URL?

    /// 첨부한 상품 사진 데이터입니다.
    public let photoData: Data?

    /// 투표에 첨부할 상품 정보를 만듭니다.
    public init(priceInWon: Int? = nil, productURL: URL? = nil, photoData: Data? = nil) {
        self.priceInWon = priceInWon
        self.productURL = productURL
        self.photoData = photoData
    }

    // 이거 여기에 존재해야 할지는 모르겠음 Feature, UseCase에서 검증해도 될 듯
    
    /// 상품 링크에 허용되는 주소인지 검증합니다.
    public static func isSupportedProductURL(_ productURL: URL) -> Bool {
        guard let scheme = productURL.scheme?.lowercased(),
              let host = productURL.host(), !host.isEmpty
        else { return false }
        return (scheme == "http" || scheme == "https") && productURL.user() == nil
    }

    /// 투표에 첨부할 수 있는 상품 정보인지 검증합니다.
    func validateForPollRegistration() throws {
        if let priceInWon = self.priceInWon, priceInWon < 0 {
            throw ShouldIBuyPollRegistrationError.negativeProductPrice
        }
        if let productURL = self.productURL, !Self.isSupportedProductURL(productURL) {
            throw ShouldIBuyPollRegistrationError.invalidProductURL
        }
    }
}

// MARK: - Sendable
// 구현할 것이 없다면, 이것은 바로 채택해도 됨.

extension ShouldIBuyProduct: Sendable {}
