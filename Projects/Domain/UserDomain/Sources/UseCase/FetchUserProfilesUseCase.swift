import Foundation

// MARK: - FetchUserProfilesUseCase

/// 사용자 프로필을 가져오는 규약.
public protocol FetchUserProfilesUseCase: Sendable {

    /// ID에 해당하는 프로필을 가져온다.
    func execute(ids: Set<UserProfile.ID>) async throws -> [UserProfile]
}

// MARK: - FetchUserProfilesUseCaseImpl

/// 저장소에서 사용자 프로필을 가져오는 구현.
public struct FetchUserProfilesUseCaseImpl {

    /// 프로필 저장소.
    private let repository: any UserProfileRepository

    /// 저장소를 받아 만든다.
    public init(repository: any UserProfileRepository) {
        self.repository = repository
    }
}

// MARK: - FetchUserProfilesUseCase

extension FetchUserProfilesUseCaseImpl: FetchUserProfilesUseCase {

    /// 저장소에서 프로필을 가져온다.
    public func execute(ids: Set<UserProfile.ID>) async throws -> [UserProfile] {
        try await self.repository.fetchProfiles(ids: ids)
    }
}
