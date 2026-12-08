import Foundation

import ShouldIBuyDomain

/// 작성 폼에서 편집하는 상품 정보입니다.
struct ShouldIBuyProductInput {

    /// 원 단위 상품 가격입니다.
    var priceInWon: Int?

    /// 첨부한 상품 링크입니다.
    var productURL: URL?

    /// 첨부한 상품 사진 데이터입니다.
    var photoData: Data?

    /// 작성 중인 상품 정보가 있는지 확인합니다.
    var hasProductInput: Bool {
        self.priceInWon != nil || self.productURL != nil || self.photoData != nil
    }

    /// 편집 중인 값을 등록 요청의 상품 값으로 변환합니다.
    var shouldIBuyProduct: ShouldIBuyProduct {
        .init(priceInWon: self.priceInWon, productURL: self.productURL, photoData: self.photoData)
    }
}
