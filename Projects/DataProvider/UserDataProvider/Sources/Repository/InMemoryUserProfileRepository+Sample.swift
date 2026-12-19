import Foundation

import UserDomain

// MARK: - InMemoryUserProfileRepository.sampleProfiles

public extension InMemoryUserProfileRepository {

    /// 샘플 프로필 여덟 개. 지우(`user-2`)는 프로필 이미지가 없고, 하은(`user-4`)은 그룹이 없다.
    static let sampleProfiles: [UserProfile] = [
        ("홍길동", "gildong"), ("서연", "seoyeon"), ("지우", nil), ("민준", "author3"),
        ("하은", "author4"), ("도윤", "author5"), ("서아", "author6"), ("지호", "author7")
    ]
        .enumerated()
        .map { index, item in
            UserProfile(
                id: "user-\(index)",
                nickname: item.0,
                imageURL: item.1.flatMap { URL(string: "https://picsum.photos/seed/\($0)/120/120") }
            )
        }
}
