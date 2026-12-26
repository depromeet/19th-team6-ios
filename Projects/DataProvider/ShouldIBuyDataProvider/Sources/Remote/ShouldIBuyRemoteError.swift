// MARK: - ShouldIBuyRemoteError

/// 서버 응답을 도메인 모델로 바꾸다 던지는 실패.
enum ShouldIBuyRemoteError: Error {

    /// 있어야 할 값이 응답에 없다. 빠진 필드 이름을 담는다. 예: 상품에 투표했는데 `productId`가 없다.
    case missingValue(field: String)
}
