import Foundation

import GroupDomain
import UserDomain

// MARK: - InMemoryGroupRepository.sampleGroups

public extension InMemoryGroupRepository {

    /// 샘플 그룹 열두 개.
    static let sampleGroups: [GroupSummary] = [
        "우리의 절약방", "자취생 모임", "디프만", "개거지방", "0원한 무도회",
        "점심값 지키기", "무지출 챌린지", "택시 끊기", "커피 줄이기", "월급 지킴이",
        "통장 요정", "티끌 모아"
    ]
        .enumerated()
        .map { index, name in
            GroupSummary(
                id: "group-\(index)",
                name: name,
                thumbnailURL: URL(string: "https://picsum.photos/seed/group\(index)/200/200")
            )
        }

    /// 샘플 현재 사용자의 ID.
    static let sampleCurrentUserID = "user-0"

    /// 샘플 사용자별 소속 그룹. 사용자 ID는 사용자 샘플(`user-0`…`user-7`)과 맞춘다.
    static let sampleMemberships: [UserProfile.ID: Set<GroupSummary.ID>] = [
        "user-0": ["group-0", "group-1", "group-5"],
        "user-1": ["group-0", "group-1", "group-2"],
        "user-2": ["group-0"],
        "user-3": ["group-0", "group-1"],
        "user-4": [],
        "user-5": ["group-1"],
        "user-6": ["group-0", "group-2"],
        "user-7": ["group-1", "group-6"]
    ]
}
