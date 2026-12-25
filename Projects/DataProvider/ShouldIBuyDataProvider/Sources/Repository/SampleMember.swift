import Foundation

import GroupDomain
import UserDomain

// MARK: - SampleMember

/// 살까말까와 댓글 샘플에 나오는 사람. 서버가 글, 댓글과 함께 내려 주는 프로필과 그룹을 흉내 낸다.
struct SampleMember {

    /// 프로필.
    let profile: UserProfile

    /// 속한 그룹의 ID.
    let groupIDs: Set<GroupSummary.ID>
}

// MARK: - 샘플

extension SampleMember {

    /// 샘플 사람 여덟 명. ID는 순서대로 0부터 7이다. 지우(2)는 프로필 이미지가 없고, 하은(4)은 그룹이 없다.
    static let all: [SampleMember] = [
        ("홍길동", "gildong", [0, 1, 5]),
        ("서연", "seoyeon", [0, 1, 2]),
        ("지우", nil, [0]),
        ("민준", "author3", [0, 1]),
        ("하은", "author4", []),
        ("도윤", "author5", [1]),
        ("서아", "author6", [0, 2]),
        ("지호", "author7", [1, 6])
    ]
        .enumerated()
        .map { index, item in
            SampleMember(
                profile: UserProfile(
                    id: Int64(index),
                    nickname: item.0,
                    imageURL: item.1.flatMap { URL(string: "https://picsum.photos/seed/\($0)/120/120") }
                ),
                groupIDs: item.2
            )
        }

    /// 이 앱을 쓰는 나. 홍길동이다.
    static let me = all[0]

    /// 댓글 옆에 보일 수 있는 그룹. ID와 이름은 그룹 저장소의 샘플과 맞춘다.
    private static let groups: [GroupSummary] = [
        (0, "우리의 절약방"), (1, "자취생 모임"), (2, "디프만"),
        (5, "점심값 지키기"), (6, "무지출 챌린지")
    ]
        .map { id, name in
            GroupSummary(
                id: id,
                name: name,
                thumbnailURL: URL(string: "https://picsum.photos/seed/group\(id)/200/200")
            )
        }

    /// 글이 올라온 그룹 중 내가 볼 수 있는 그룹. 작성자는 글을 올린 그룹에 모두 속해 있으므로, 내가 속한 그룹만 남긴다.
    static func sharedGroups(postGroupIDs: Set<GroupSummary.ID>) -> [GroupSummary] {
        self.groups.filter { postGroupIDs.contains($0.id) && self.me.groupIDs.contains($0.id) }
    }

    /// 글의 공유 그룹 중 이 사람이 속한 그룹. 이 사람의 댓글 옆에 보인다.
    func groups(in sharedGroups: [GroupSummary]) -> [GroupSummary] {
        sharedGroups.filter { self.groupIDs.contains($0.id) }
    }
}
