import Network

// MARK: - GroupAPI

/// 내 그룹 목록과 참여 요청의 경로를 정의한다.
enum GroupAPI {

    /// 필터를 생략해 참여 중인 모든 방을 조회한다.
    static func fetchMyGroups() -> Endpoint<[GroupResponse]> {
        Endpoint(path: "/api/v1/groups")
    }

    /// 기본 사진을 쓰면 thumbnailUrl을 생략한다.
    static func createGroup(name: String, thumbnailURL: String?) -> Endpoint<GroupResponse> {
        Endpoint(
            path: "/api/v1/groups",
            method: .post,
            body: GroupCreateRequest(name: name, thumbnailUrl: thumbnailURL)
        )
    }

    /// 입력한 초대코드로 방에 참여한다.
    static func joinGroup(inviteCode: String) -> Endpoint<GroupResponse> {
        Endpoint(path: "/api/v1/groups/join", method: .post, body: ["inviteCode": inviteCode])
    }
}

// MARK: - GroupCreateRequest

/// 생성 시 서버가 받는 이름과 공개 이미지 주소다.
private struct GroupCreateRequest: Encodable {

    /// 앞뒤 공백을 정리한 방 이름이다.
    let name: String
    /// 기본 캐릭터를 쓰면 nil이다.
    let thumbnailUrl: String?
}
