import FeatureUtils

// MARK: - FavoritePolicy

/// 내 즐겨찾기 화면과 시트들이 같이 따르는 기획 규칙.
enum FavoritePolicy {

    /// 저장할 수 있는 즐겨찾기의 최대 개수.
    static let maximumCount = 14

    /// 내용의 최대 글자 수.
    static let maximumContentLength = 20

    /// 금액의 최댓값(원).
    static let maximumAmount = 99_999_999

    /// 최대 금액을 넘겨 입력했을 때 보여 줄 안내.
    static let maximumAmountMessage = "최대 \(AmountFormat.number(maximumAmount))원까지 입력할 수 있어요"
}
