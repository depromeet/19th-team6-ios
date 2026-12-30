import GroupDomain
import ShouldIBuyDomain

extension VoteAudience {

    /// 그룹을 누를 때마다 시트 안에서만 선택을 반전한다.
    func toggling(groupID: GroupSummary.ID) -> Self {
        var ids = self.ids
        if !ids.insert(groupID).inserted {
            ids.remove(groupID)
        }
        return Self(ids: ids, community: self.community)
    }
}
