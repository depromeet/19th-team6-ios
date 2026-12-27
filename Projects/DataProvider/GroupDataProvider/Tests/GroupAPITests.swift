import Foundation
import Testing

@testable import GroupDataProvider

/// 그룹 서버와 주고받는 필드 이름과 값 변환을 검증한다.
struct GroupAPITests {

    /// 사진을 생략하거나 업로드한 주소를 전달한다.
    @Test func createBody() throws {
        for url in [nil, "https://example.org/image.jpg"] {
            let endpoint = GroupAPI.createGroup(name: "절약방", thumbnailURL: url)
            let payload = try #require(endpoint.body)
            let data = try JSONEncoder().encode(payload)
            let body = try JSONDecoder().decode([String: String].self, from: data)
            #expect(endpoint.path == "/api/v1/groups")
            #expect(body["name"] == "절약방")
            #expect(body["thumbnailUrl"] == url)
        }
    }

    /// 초대코드는 가입 요청 본문에 담는다.
    @Test func joinBody() throws {
        let endpoint = GroupAPI.joinGroup(inviteCode: "SAVE4821")
        let payload = try #require(endpoint.body)
        let data = try JSONEncoder().encode(payload)
        let body = try JSONDecoder().decode([String: String].self, from: data)
        #expect(endpoint.path == "/api/v1/groups/join")
        #expect(body == ["inviteCode": "SAVE4821"])
    }

    /// 상세 응답에서 목록에 필요한 값만 추린다.
    @Test func summary() throws {
        let data = Data(#"{"id":42,"name":"절약방","thumbnailUrl":null,"members":[]}"#.utf8)
        let group = try JSONDecoder().decode(GroupResponse.self, from: data).toDomain()
        #expect(group.id == "42")
        #expect(group.name == "절약방")
        #expect(group.thumbnailURL == nil)
    }
}
