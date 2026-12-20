import Foundation

import UserDomain

// MARK: - GroupRepository

/// 그룹 데이터를 가져오는 저장소 규약.
public protocol GroupRepository: Sendable {

    /// 내가 속한 그룹을 가져온다.
    func fetchMyGroups() async throws -> [GroupSummary]

    /// 나와 각 사용자가 함께 속한 그룹을 가져온다. 키는 사용자 ID이고, 함께 속한 그룹이 없으면 빈 배열이다.
    /// 배열은 보여 줄 순서대로 정렬되어 있고, 맨 앞이 대표 그룹이다.
    func fetchCommonGroups(with userIDs: Set<UserProfile.ID>) async throws -> [UserProfile.ID: [GroupSummary]]
}
