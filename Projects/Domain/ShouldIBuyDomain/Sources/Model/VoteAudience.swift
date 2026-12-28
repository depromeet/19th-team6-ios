import GroupDomain

/// 투표를 공개할 그룹이다. 작성 중에는 선택한 그룹이 없을 수 있다.
public struct VoteAudience: Sendable, Equatable {

    public let ids: Set<GroupSummary.ID>

    public init(ids: Set<GroupSummary.ID> = []) {
        self.ids = ids
    }

    /// 그룹을 하나 이상 선택해야 등록할 수 있다.
    public var isValid: Bool { !self.ids.isEmpty }
}
