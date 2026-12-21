import Foundation

// MARK: - FetchUserProfileUseCase

/// 사용자 프로필 한 명을 가져오는 규약.
public protocol FetchUserProfileUseCase: Sendable {

    /// ID에 해당하는 프로필을 가져온다.
    func execute(id: UserProfile.ID) async throws -> UserProfile
}

// MARK: - FetchUserProfileUseCaseImpl

/// 저장소에서 사용자 프로필 한 명을 가져오는 구현.
public struct FetchUserProfileUseCaseImpl {

    /// 프로필 저장소.
    private let repository: any UserProfileRepository

    /// 저장소를 받아 만든다.
    public init(repository: any UserProfileRepository) {
        self.repository = repository
    }
}

// MARK: - FetchUserProfileUseCase

extension FetchUserProfileUseCaseImpl: FetchUserProfileUseCase {

    /// ID에 해당하는 프로필을 가져온다.
    public func execute(id: UserProfile.ID) async throws -> UserProfile {
        try await self.repository.fetchProfile(id: id)
    }
}
