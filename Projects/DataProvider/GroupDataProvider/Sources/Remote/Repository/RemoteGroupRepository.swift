import GroupDomain
import Network

// MARK: - RemoteGroupRepository

/// 앱이 공유하는 인증 클라이언트로 참여 중인 방을 조회하고 새 방에 참여한다.
public struct RemoteGroupRepository: Sendable {

    /// 그룹 요청과 사진 업로드 주소 발급에 사용한다.
    private let client: APIClient

    /// 앱에서 다른 저장소와 같은 클라이언트를 주입받는다.
    public init(client: APIClient) {
        self.client = client
    }
}

// MARK: - GroupRepository

extension RemoteGroupRepository: GroupRepository {

    /// 서버가 정한 최신 메시지 순서를 유지한다.
    public func fetchMyGroups() async throws -> [GroupSummary] {
        let groups: [GroupResponse] = try await client.send(GroupAPI.fetchMyGroups())
        return groups.map { $0.toDomain() }
    }
}
