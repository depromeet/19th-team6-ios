import Foundation

// MARK: - UserProfileRepository

/// 사용자 프로필을 가져오는 저장소 규약.
public protocol UserProfileRepository: Sendable {

    /// ID에 해당하는 프로필을 가져온다.
    func fetchProfile(id: UserProfile.ID) async throws -> UserProfile

    /// ID에 해당하는 프로필을 가져온다. 없는 사용자는 결과에서 빠진다.
    func fetchProfiles(ids: Set<UserProfile.ID>) async throws -> [UserProfile]
}
