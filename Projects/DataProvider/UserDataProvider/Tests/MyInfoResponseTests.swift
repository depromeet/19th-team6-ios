import Foundation
import Testing

@testable import UserDataProvider
import UserDomain

/// 내 정보 응답을 쓰는 곳마다 필요한 값으로 바꾸는지 검증한다.
struct MyInfoResponseTests {

    /// 사진을 정하지 않은 회원은 사진 주소가 없다.
    @Test func withoutPhoto() throws {
        let response = try self.decode(profileImageUrl: "null")

        #expect(response.toProfile() == UserProfile(id: 7, nickname: "채연", imageURL: nil))
        #expect(response.toRegistration() == SignUpRegistration(name: "채연", agreesToMarketing: true))
    }

    /// 사진을 정했으면 주소를 프로필에 담는다.
    @Test func withPhoto() throws {
        let response = try self.decode(profileImageUrl: #""https://example.org/me.jpg""#)

        #expect(response.toProfile().imageURL == URL(string: "https://example.org/me.jpg"))
    }

    /// 쓰지 않는 필드도 서버가 주는 그대로 넣어 읽는다.
    private func decode(profileImageUrl: String) throws -> MyInfoResponse {
        let json = #"""
        {
            "memberId": 7, "nickname": "채연", "profileImageUrl": \#(profileImageUrl), "communityNickname": null,
            "provider": "KAKAO", "onboardingCompleted": true, "marketingAgreed": true
        }
        """#
        return try JSONDecoder().decode(MyInfoResponse.self, from: Data(json.utf8))
    }
}
