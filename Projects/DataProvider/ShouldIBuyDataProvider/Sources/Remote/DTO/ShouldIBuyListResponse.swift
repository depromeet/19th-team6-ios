import ShouldIBuyDomain

// MARK: - ShouldIBuyListResponse

/// `GET /api/v1/should-i-buys`의 `data`. 쓰는 필드만 읽는다.
struct ShouldIBuyListResponse: Decodable, Sendable {

    /// 투표 중인 글. 최신순이다.
    let items: [ShouldIBuySummaryResponse]
}

// MARK: - 도메인 변환

extension ShouldIBuyListResponse {

    /// 도메인 목록으로 바꾼다. 서버가 준 순서를 그대로 따른다.
    func toDomain() throws -> [ShouldIBuySummary] {
        try self.items.map { try $0.toDomain() }
    }
}
