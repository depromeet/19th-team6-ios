// MARK: - ShouldIBuyAudienceGroup

/// 투표를 게시할 수 있는 그룹입니다.
public struct ShouldIBuyAudienceGroup {

    /// 그룹의 식별자입니다.
    public let id: String

    /// 그룹에 표시할 이름입니다.
    public let name: String

    /// 그룹 목록에 표시할 멤버 설명입니다.
    public let members: String

    /// 그룹 표시 정보를 만듭니다.
    public init(id: String, name: String, members: String) {
        self.id = id
        self.name = name
        self.members = members
    }
}

// MARK: - Identifiable

extension ShouldIBuyAudienceGroup: Identifiable {}
