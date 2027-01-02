import Network

// MARK: - MyInfoAPI

/// 로그인한 회원 자신의 정보를 조회하는 요청을 만든다.
enum MyInfoAPI {

    /// 내 이름과 사진, 가입을 마쳤는지를 가져온다.
    static func fetchMyInfo() -> Endpoint<MyInfoResponse> {
        Endpoint(path: "/api/v1/members/me")
    }
}
