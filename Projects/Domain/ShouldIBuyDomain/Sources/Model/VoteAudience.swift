import GroupDomain

/// 그룹과 커뮤니티 중 투표를 공개할 대상을 나타낸다.
public struct VoteAudience: Sendable, Equatable {

    /// 선택한 그룹의 식별자다.
    public let ids: Set<GroupSummary.ID>
    /// 익명 사용자에게도 공개할지 나타낸다.
    public let community: Bool

    /// 처음 작성할 때는 공개 대상이 없다.
    public init(ids: Set<GroupSummary.ID> = [], community: Bool = false) {
        self.ids = ids
        self.community = community
    }

    /// 한 곳 이상 골라야 게시할 수 있다.
    public var isValid: Bool { !self.ids.isEmpty || self.community }
}
