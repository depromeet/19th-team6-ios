import Foundation

import GroupDomain
import UserDomain

// MARK: - InMemoryGroupRepository

/// 그룹 목록을 메모리에 들고 있는 저장소. 서버가 생기기 전까지 쓴다.
public struct InMemoryGroupRepository {

    /// 들고 있는 그룹 목록.
    private let groups: [GroupSummary]

    /// 사용자별로 속한 그룹 ID. 서버가 알고 있는 소속을 흉내 낸다.
    private let memberships: [UserProfile.ID: Set<GroupSummary.ID>]

    /// 이 앱을 쓰는 사용자의 ID.
    private let currentUserID: UserProfile.ID

    /// 샘플 그룹과 소속을 들고 시작한다.
    public init() {
        self.init(groups: Self.sampleGroups, memberships: Self.sampleMemberships, currentUserID: Self.sampleCurrentUserID)
    }

    /// 그룹 목록과 사용자별 소속을 받아 만든다.
    public init(groups: [GroupSummary], memberships: [UserProfile.ID: Set<GroupSummary.ID>], currentUserID: UserProfile.ID) {
        self.groups = groups
        self.memberships = memberships
        self.currentUserID = currentUserID
    }
}

// MARK: - GroupRepository

extension InMemoryGroupRepository: GroupRepository {

    /// 들고 있는 그룹 목록을 돌려준다.
    public func fetchMyGroups() async throws -> [GroupSummary] {
        self.groups
    }

    /// 현재 사용자와 각 사용자가 함께 속한 그룹을 돌려준다.
    public func fetchCommonGroups(with userIDs: Set<UserProfile.ID>) async throws -> [UserProfile.ID: [GroupSummary]] {
        let myGroupIDs = self.memberships[self.currentUserID] ?? []
        return Dictionary(uniqueKeysWithValues: userIDs.map { userID in
            let commonIDs = myGroupIDs.intersection(self.memberships[userID] ?? [])
            return (userID, self.groups.filter { commonIDs.contains($0.id) })
        })
    }
}
