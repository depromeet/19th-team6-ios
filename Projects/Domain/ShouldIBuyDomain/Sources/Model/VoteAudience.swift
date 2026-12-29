import GroupDomain

/// 투표를 공개할 그룹과 커뮤니티 공개 여부다.
public struct VoteAudience: Sendable, Equatable {

    public let ids: Set<GroupSummary.ID>

    public var community: Bool

    public init(ids: Set<GroupSummary.ID> = [], community: Bool = false) {
        self.ids = ids
        self.community = community
    }

    /// 커뮤니티만 선택해도 등록할 수 있다.
    public var isValid: Bool { self.community || !self.ids.isEmpty }
}
