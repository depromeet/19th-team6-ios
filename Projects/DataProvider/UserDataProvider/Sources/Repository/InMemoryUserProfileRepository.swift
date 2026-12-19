import Foundation

import UserDomain

// MARK: - InMemoryUserProfileRepository

/// 사용자 프로필을 메모리에 들고 있는 저장소. 서버가 생기기 전까지 쓴다.
public struct InMemoryUserProfileRepository {

    /// 들고 있는 프로필.
    private let profiles: [UserProfile]

    /// 샘플 프로필을 들고 시작한다.
    public init() {
        self.init(profiles: Self.sampleProfiles)
    }

    /// 프로필 목록을 받아 만든다.
    public init(profiles: [UserProfile]) {
        self.profiles = profiles
    }
}

// MARK: - UserProfileRepository

extension InMemoryUserProfileRepository: UserProfileRepository {

    /// ID에 해당하는 프로필을 돌려준다.
    public func fetchProfiles(ids: Set<UserProfile.ID>) async throws -> [UserProfile] {
        self.profiles.filter { ids.contains($0.id) }
    }
}
