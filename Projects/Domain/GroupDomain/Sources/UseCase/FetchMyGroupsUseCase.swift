import Foundation

// MARK: - FetchMyGroupsUseCase

/// 내가 속한 그룹 목록을 가져오는 규약.
public protocol FetchMyGroupsUseCase: Sendable {

    /// 내가 속한 그룹을 가져온다.
    func execute() async throws -> [GroupSummary]
}

// MARK: - FetchMyGroupsUseCaseImpl

/// 저장소에서 내가 속한 그룹을 가져오는 구현.
public struct FetchMyGroupsUseCaseImpl {

    /// 그룹 저장소.
    private let repository: any GroupRepository

    /// 저장소를 받아 만든다.
    public init(repository: any GroupRepository) {
        self.repository = repository
    }
}

// MARK: - FetchMyGroupsUseCase

extension FetchMyGroupsUseCaseImpl: FetchMyGroupsUseCase {

    /// 저장소에서 내가 속한 그룹을 가져온다.
    public func execute() async throws -> [GroupSummary] {
        try await self.repository.fetchMyGroups()
    }
}
