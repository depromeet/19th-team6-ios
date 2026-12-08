// MARK: - ShouldIBuyPollProducts

/// 투표 질문에 필요한 상품의 수와 비교 순서를 표현합니다.
public enum ShouldIBuyPollProducts {

    /// 상품 하나의 구매 여부를 묻습니다.
    case singleProduct(ShouldIBuyProduct)

    /// 두 상품을 A, B 순서로 비교합니다.
    case productComparison(productA: ShouldIBuyProduct, productB: ShouldIBuyProduct)

    /// 등록 검증에 사용할 상품을 투표 순서대로 반환합니다.
    var orderedProducts: [ShouldIBuyProduct] {
        switch self {
        case let .singleProduct(product):
            [product]
        case let .productComparison(productA, productB):
            [productA, productB]
        }
    }
}

// MARK: - Sendable

extension ShouldIBuyPollProducts: Sendable {}
