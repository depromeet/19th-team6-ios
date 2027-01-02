// MARK: - MyProfileRepository

/// 로그인한 회원 자신의 프로필을 조회한다.
public protocol MyProfileRepository: Sendable {

    /// 그룹에 보이는 내 이름과 사진을 가져온다.
    func fetchMyProfile() async throws -> UserProfile
}
