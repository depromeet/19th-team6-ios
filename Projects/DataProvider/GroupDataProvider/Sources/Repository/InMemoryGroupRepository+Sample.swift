import Foundation

import GroupDomain

// MARK: - InMemoryGroupRepository.sampleGroups

public extension InMemoryGroupRepository {

    /// 시연 시나리오의 방 세 개.
    static let sampleGroups: [GroupSummary] = [
        ("우리의 절약방", "group-savings", 12),
        ("자취생 모임", "group-living-alone", 3),
        ("디프만", "group-depromeet", 0)
    ]
        .enumerated()
        .map { index, item in
            GroupSummary(
                id: "group-\(index)",
                name: item.0,
                // 피그마 그룹 홈의 방 사진.
                thumbnailURL: Bundle.module.url(forResource: item.1, withExtension: "jpg", subdirectory: "SampleImages")
                    ?? Bundle.module.url(forResource: item.1, withExtension: "jpg"),
                unreadCount: item.2
            )
        }
}
