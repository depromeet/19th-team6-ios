import Foundation

/// 내가 속한 그룹 목록을 가져오는 규약.
public protocol FetchMyGroupsUseCase: Sendable {
    
    /// 내가 속한 그룹을 가져온다.
    func execute() async throws -> [GroupSummary]
}
