import DataProviderUtils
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

// MARK: - GroupRepository, GroupEntryRepository

extension RemoteGroupRepository: GroupRepository, GroupEntryRepository {

    /// 서버가 정한 최신 메시지 순서를 유지한다.
    public func fetchMyGroups() async throws -> [GroupSummary] {
        let groups: [GroupResponse] = try await client.send(GroupAPI.fetchMyGroups())
        return groups.map { $0.toDomain() }
    }

    /// 사진이 있으면 업로드를 마친 뒤에만 그룹을 만든다.
    public func create(submission: GroupSubmission) async throws -> GroupSummary {
        var thumbnailURL: String?
        if let photo = submission.photo {
            let uploader = PresignedImageUploader(client: self.client)
            do {
                guard let url = try await uploader.upload([photo], purpose: .chat).first else {
                    throw GroupCreationError.photoUploadFailed
                }
                thumbnailURL = url.absoluteString
            } catch {
                try Task.checkCancellation()
                throw GroupCreationError.photoUploadFailed
            }
        }
        try Task.checkCancellation()
        let endpoint = GroupAPI.createGroup(name: submission.name, thumbnailURL: thumbnailURL)
        do {
            let group: GroupResponse = try await client.send(endpoint)
            return group.toDomain()
        } catch {
            switch error {
            case .transport, .decoding:
                throw GroupCreationError.confirmationUnavailable
            default:
                throw error
            }
        }
    }

    /// 없는 코드와 중복 가입, 통신 실패를 구분한다.
    public func join(inviteCode: String) async throws -> GroupSummary {
        do {
            let group: GroupResponse = try await client.send(GroupAPI.joinGroup(inviteCode: inviteCode))
            return group.toDomain()
        } catch {
            guard case let .server(_, body) = error else {
                throw error
            }

            switch body?.code {
            case "G003":
                throw GroupJoinError.invalidCode
            case "G004":
                throw GroupJoinError.alreadyJoined
            default:
                throw error
            }
        }
    }
}
