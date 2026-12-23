import Foundation

import GroupDomain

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
}
