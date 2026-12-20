import Foundation

import UserDomain

// MARK: - FetchCommonGroupsUseCase

/// 나와 다른 사용자들이 함께 속한 그룹을 가져오는 규약.
public protocol FetchCommonGroupsUseCase: Sendable {

    /// 사용자별로 나와 함께 속한 그룹을 가져온다. 함께 속한 그룹이 없으면 빈 배열이다.
    /// 배열은 보여 줄 순서대로 정렬되어 있고, 맨 앞이 대표 그룹이다.
    func execute(with userIDs: Set<UserProfile.ID>) async throws -> [UserProfile.ID: [GroupSummary]]
}

// MARK: - FetchCommonGroupsUseCaseImpl

/// 저장소에서 공통 그룹을 가져오는 구현.
public struct FetchCommonGroupsUseCaseImpl {

    /// 그룹 저장소.
    private let repository: any GroupRepository

    /// 저장소를 받아 만든다.
    public init(repository: any GroupRepository) {
        self.repository = repository
    }
}

// MARK: - FetchCommonGroupsUseCase

extension FetchCommonGroupsUseCaseImpl: FetchCommonGroupsUseCase {

    /// 저장소에서 공통 그룹을 가져온다.
    public func execute(with userIDs: Set<UserProfile.ID>) async throws -> [UserProfile.ID: [GroupSummary]] {
        try await self.repository.fetchCommonGroups(with: userIDs)
    }
}
