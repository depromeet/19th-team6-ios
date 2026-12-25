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

    /// 샘플 사람 여덟 명. ID는 순서대로 `user-0`…`user-7`이다. 지우(`user-2`)는 프로필 이미지가 없고, 하은(`user-4`)은 그룹이 없다.
    static let all: [SampleMember] = [
        ("홍길동", "gildong", ["group-0", "group-1", "group-5"]),
        ("서연", "seoyeon", ["group-0", "group-1", "group-2"]),
        ("지우", nil, ["group-0"]),
        ("민준", "author3", ["group-0", "group-1"]),
        ("하은", "author4", []),
        ("도윤", "author5", ["group-1"]),
        ("서아", "author6", ["group-0", "group-2"]),
        ("지호", "author7", ["group-1", "group-6"])
    ]
        .enumerated()
        .map { index, item in
            SampleMember(
                profile: UserProfile(
                    id: "user-\(index)",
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
        ("group-0", "우리의 절약방"), ("group-1", "자취생 모임"), ("group-2", "디프만"),
        ("group-5", "점심값 지키기"), ("group-6", "무지출 챌린지")
    ]
        .map { id, name in
            GroupSummary(
                id: id,
                name: name,
                thumbnailURL: URL(string: "https://picsum.photos/seed/\(id.replacing("-", with: ""))/200/200")
            )
        }

    /// 글이 올라온 그룹 중 이 사람이 속한 그룹. 글 작성자가 내가 아니면 내가 속한 그룹으로 한 번 더 좁힌다.
    func groups(in postGroupIDs: Set<GroupSummary.ID>, isMyPost: Bool) -> [GroupSummary] {
        let sharedIDs = self.groupIDs.intersection(postGroupIDs)
        let visibleIDs = isMyPost ? sharedIDs : sharedIDs.intersection(Self.me.groupIDs)
        return Self.groups.filter { visibleIDs.contains($0.id) }
    }
}
