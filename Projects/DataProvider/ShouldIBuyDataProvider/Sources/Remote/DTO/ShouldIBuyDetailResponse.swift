import ShouldIBuyDomain

// MARK: - ShouldIBuyDetailResponse

/// 글 하나의 상세. 상세 조회, 투표, 취소, 결정이 모두 이 모양의 `data`를 준다. 쓰는 필드만 읽는다.
struct ShouldIBuyDetailResponse: Decodable, Sendable {

    /// 글. 목록에서 주는 것과 같은 모양이다.
    let shouldIBuy: ShouldIBuySummaryResponse
}

// MARK: - 도메인 변환

extension ShouldIBuyDetailResponse {

    /// 내가 보는 살까말까로 바꾼다.
    func toDomain() throws -> ShouldIBuySummary {
        try self.shouldIBuy.toDomain()
    }
}
