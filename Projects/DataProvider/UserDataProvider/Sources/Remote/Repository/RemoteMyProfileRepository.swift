import Network
import UserDomain

// MARK: - RemoteMyProfileRepository

/// 서버에 저장된 내 프로필을 가져온다.
public struct RemoteMyProfileRepository: Sendable {

    /// 로그인한 회원의 토큰을 붙여 보내는 클라이언트다.
    private let client: APIClient

    /// 요청을 보낼 클라이언트를 받는다.
    public init(client: APIClient) {
        self.client = client
    }
}

// MARK: - MyProfileRepository

extension RemoteMyProfileRepository: MyProfileRepository {

    /// 가입할 때 입력한 이름도 서버에 저장돼 있어 여기서 함께 온다.
    public func fetchMyProfile() async throws -> UserProfile {
        let response: MyInfoResponse = try await self.client.send(MyInfoAPI.fetchMyInfo())
        return response.toProfile()
    }
}
