// MARK: - ShouldIBuyPollFormat

/// 작성 화면에서 전환할 수 있는 구매 고민 투표 형식입니다.
enum ShouldIBuyPollFormat {

    /// 상품 하나의 구매 여부를 묻는 폼입니다.
    case singleProduct

    /// A와 B 중 하나를 고르는 폼입니다.
    case productComparison

    /// 작성 화면에 표시하는 투표 형식 이름입니다.
    var title: String {
        switch self {
        case .singleProduct:
            "살까 말까"
        case .productComparison:
            "뭐 살까"
        }
    }
}

// MARK: - CaseIterable

extension ShouldIBuyPollFormat: CaseIterable {}
