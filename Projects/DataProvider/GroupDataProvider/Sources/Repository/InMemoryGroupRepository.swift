import Foundation

import GroupDomain

// MARK: - InMemoryGroupRepository

/// 데모 실행 중 생성하거나 가입한 그룹을 공유한다.
public actor InMemoryGroupRepository {

    /// 데모에서 입장할 수 있는 그룹의 초대코드다.
    public static let sampleInviteCode = "SAVE4821"

    /// 현재 사용자가 속한 그룹이다.
    private var groups: [GroupSummary]

    /// 이 저장소가 만든 임시 사진만 종료 시 정리한다.
    private var photos: [URL] = []

    /// 샘플 목록으로 시작한다.
    public init() {
        self.init(groups: Self.sampleGroups)
    }

    /// 테스트에 필요한 초기 목록을 받는다.
    public init(groups: [GroupSummary]) {
        self.groups = groups
    }

    /// 저장소가 사라질 때 데모용 썸네일을 삭제한다.
    deinit {
        for url in photos {
            try? FileManager.default.removeItem(at: url)
        }
    }
}

// MARK: - GroupRepository, GroupEntryRepository

extension InMemoryGroupRepository: GroupRepository, GroupEntryRepository {

    /// 현재 참여 중인 그룹을 반환한다.
    public func fetchMyGroups() async throws -> [GroupSummary] {
        self.groups
    }

    /// 사진을 선택한 경우만 임시 파일을 만들고 그룹을 추가한다.
    public func create(submission: GroupSubmission) async throws -> GroupSummary {
        var number = self.groups.count + 1
        while self.groups.contains(where: { $0.id == GroupSummary.ID(number) }) {
            number += 1
        }
        let id = GroupSummary.ID(number)
        let thumbnailURL = try submission.photo.map { data in
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
                .appendingPathExtension("jpg")
            try data.write(to: url, options: .atomic)
            self.photos.append(url)
            return url
        }
        let group = GroupSummary(id: id, name: submission.name, thumbnailURL: thumbnailURL)
        self.groups.append(group)
        return group
    }

    /// 서버와 동일하게 이미 가입한 그룹은 중복 입장을 거절한다.
    public func join(inviteCode: String) async throws -> GroupSummary {
        guard inviteCode == Self.sampleInviteCode else {
            throw GroupJoinError.invalidCode
        }

        let group = GroupSummary(id: GroupSummary.ID(-1), name: "초대코드로 들어간 방", thumbnailURL: nil)
        if self.groups.contains(where: { $0.id == group.id }) {
            throw GroupJoinError.alreadyJoined
        }

        self.groups.append(group)
        return group
    }
}
