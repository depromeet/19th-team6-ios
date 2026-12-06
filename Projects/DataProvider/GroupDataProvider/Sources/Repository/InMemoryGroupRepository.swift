import Foundation

import GroupDomain

// MARK: - InMemoryGroupRepository

/// 그룹 목록을 메모리에 들고 있는 저장소. 서버가 생기기 전까지 쓴다.
public struct InMemoryGroupRepository {

    /// 들고 있는 그룹 목록.
    private let groups: [GroupSummary]

    /// 샘플 그룹을 들고 시작한다.
    public init() {
        self.init(groups: Self.sampleGroups)
    }

    /// 그룹 목록을 받아 만든다.
    public init(groups: [GroupSummary]) {
        self.groups = groups
    }
}

// MARK: - GroupRepository

extension InMemoryGroupRepository: GroupRepository {

    /// 들고 있는 그룹 목록을 돌려준다.
    public func fetchMyGroups() async throws -> [GroupSummary] {
        self.groups
    }
}
