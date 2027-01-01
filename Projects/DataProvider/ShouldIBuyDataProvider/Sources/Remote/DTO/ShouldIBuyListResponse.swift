import ShouldIBuyDomain

// MARK: - ShouldIBuyListResponse

/// `GET /api/v1/should-i-buys`의 `data`. 쓰는 필드만 읽는다.
struct ShouldIBuyListResponse: Decodable, Sendable {

    /// 내 그룹들에 올라온 남의 글 중 투표 중인 글. 최신순이다.
    let groupItems: [ShouldIBuySummaryResponse]

    /// 내가 쓴 글 중 투표 중인 글. 최신순이다.
    let mineItems: [ShouldIBuySummaryResponse]
}

// MARK: - 도메인 변환

extension ShouldIBuyListResponse {

    /// 도메인 목록 하나로 합친다. 그룹 글이 앞, 내 글이 뒤고, 각각 서버가 준 순서를 따른다.
    func toDomain() throws -> [ShouldIBuySummary] {
        try (self.groupItems + self.mineItems).map { try $0.toDomain() }
    }
}
