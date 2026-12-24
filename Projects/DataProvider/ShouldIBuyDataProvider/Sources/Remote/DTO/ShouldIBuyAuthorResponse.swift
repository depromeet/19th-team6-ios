import Foundation

import UserDomain

// MARK: - ShouldIBuyAuthorResponse

/// 글이나 댓글을 쓴 사람.
struct ShouldIBuyAuthorResponse: Decodable, Sendable {

    /// 회원 ID.
    let memberId: Int64

    /// 닉네임.
    let nickname: String

    /// 프로필 이미지 주소. 없으면 `nil`이다.
    let profileImageUrl: URL?
}

// MARK: - 도메인 변환

extension ShouldIBuyAuthorResponse {

    /// 사용자 프로필로 바꾼다.
    func toDomain() -> UserProfile {
        UserProfile(id: self.memberId, nickname: self.nickname, imageURL: self.profileImageUrl)
    }
}
