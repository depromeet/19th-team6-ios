// MARK: - FetchMyProfileUseCase

/// 로그인한 회원 자신의 프로필을 조회한다.
public protocol FetchMyProfileUseCase: Sendable {

    /// 그룹에 보이는 내 이름과 사진을 가져온다.
    func execute() async throws -> UserProfile
}

// MARK: - FetchMyProfileUseCaseImpl

/// 프로필 저장소에 조회를 요청한다.
public struct FetchMyProfileUseCaseImpl: Sendable {

    /// 내 프로필을 가져올 저장소다.
    private let repository: any MyProfileRepository

    /// 프로필을 조회할 저장소를 받는다.
    public init(repository: any MyProfileRepository) {
        self.repository = repository
    }
}

// MARK: - FetchMyProfileUseCase

extension FetchMyProfileUseCaseImpl: FetchMyProfileUseCase {

    /// 저장소가 준 프로필을 그대로 전달한다.
    public func execute() async throws -> UserProfile {
        try await self.repository.fetchMyProfile()
    }
}
