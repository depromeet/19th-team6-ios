import Network

// MARK: - GroupAPI

/// 내 그룹 목록과 참여 요청의 경로를 정의한다.
enum GroupAPI {

    /// 필터를 생략해 참여 중인 모든 방을 조회한다.
    static func fetchMyGroups() -> Endpoint<[GroupResponse]> {
        Endpoint(path: "/api/v1/groups")
    }
}
