import Foundation

import UserDomain

// MARK: - MyInfoResponse

/// 온보딩 요청과 `GET /api/v1/members/me`의 `data`. 가입 확인과 프로필에 필요한 필드만 읽는다.
struct MyInfoResponse: Decodable, Sendable {

    /// 회원 ID다.
    let memberId: Int64
    /// 서버가 저장한 이름이다.
    let nickname: String
    /// 프로필 사진 주소. 사진을 정하지 않았으면 `nil`이다.
    let profileImageUrl: URL?
    /// 온보딩을 완료했는지 나타낸다.
    let onboardingCompleted: Bool
    /// 이벤트 알림 수신에 동의했는지 나타낸다. 온보딩 전이면 false다.
    let marketingAgreed: Bool

    /// 저장된 이름과 알림 수신 여부를 가입 정보로 옮긴다.
    func toRegistration() -> SignUpRegistration {
        SignUpRegistration(name: self.nickname, agreesToMarketing: self.marketingAgreed)
    }

    /// 그룹에 보이는 이름과 사진을 프로필로 옮긴다.
    func toProfile() -> UserProfile {
        UserProfile(id: self.memberId, nickname: self.nickname, imageURL: self.profileImageUrl)
    }
}
