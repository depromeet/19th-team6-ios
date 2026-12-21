import Foundation

import UserDomain

// MARK: - GroupRepository

/// 그룹 데이터를 가져오는 저장소 규약.
public protocol GroupRepository: Sendable {

    /// 내가 속한 그룹을 가져온다.
    func fetchMyGroups() async throws -> [GroupSummary]

    /// 나와 다른 사용자들이 함께 속한 그룹을 가져온다. 키는 다른 사용자들의 ID이다.
    func fetchCommonGroups(with userIDs: Set<UserProfile.ID>) async throws -> [UserProfile.ID: [GroupSummary]]
}
