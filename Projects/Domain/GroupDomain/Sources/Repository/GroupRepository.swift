import Foundation

// MARK: - GroupRepository

/// 그룹 데이터를 가져오는 저장소 규약.
public protocol GroupRepository: Sendable {

    /// 내가 속한 그룹을 가져온다.
    func fetchMyGroups() async throws -> [GroupSummary]
}
