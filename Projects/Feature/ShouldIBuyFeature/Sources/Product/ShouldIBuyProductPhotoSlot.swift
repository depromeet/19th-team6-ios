// MARK: - ShouldIBuyProductPhotoSlot

/// 작성 중인 상품의 사진 첨부 위치입니다.
enum ShouldIBuyProductPhotoSlot {

    /// 살까말까 투표의 상품 사진입니다.
    case singleProduct

    /// 뭐 사지 투표의 상품 A 사진입니다.
    case productA

    /// 뭐 사지 투표의 상품 B 사진입니다.
    case productB
}

// MARK: - Hashable

extension ShouldIBuyProductPhotoSlot: Hashable {}
