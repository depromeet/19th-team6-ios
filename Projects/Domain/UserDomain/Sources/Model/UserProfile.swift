import Foundation

// MARK: - UserProfile

/// 다른 사람에게 보이는 사용자 프로필.
public struct UserProfile: Identifiable, Equatable, Sendable {

    /// 사용자 ID.
    public let id: String

    /// 닉네임.
    public let nickname: String

    /// 프로필 이미지 주소. 없으면 `nil`.
    public let imageURL: URL?

    /// 프로필을 만든다.
    public init(id: String, nickname: String, imageURL: URL?) {
        self.id = id
        self.nickname = nickname
        self.imageURL = imageURL
    }
}
