import UserDomain

// MARK: - MockMyProfileRepository

/// 데모에서 늘 같은 프로필을 돌려준다.
public struct MockMyProfileRepository: Sendable {

    /// 샘플 프로필을 든 채 시작한다.
    public init() {}
}

// MARK: - MyProfileRepository

extension MockMyProfileRepository: MyProfileRepository {

    /// 사진을 정하지 않은 회원으로 본다.
    public func fetchMyProfile() async throws -> UserProfile {
        UserProfile(id: 1, nickname: "뭉치", imageURL: nil)
    }
}
