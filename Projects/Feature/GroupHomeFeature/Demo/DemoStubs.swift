import GroupDomain

// MARK: - StubFetchMyGroupsUseCase

/// 받아 둔 그룹을 그대로 돌려주는 stub.
nonisolated struct StubFetchMyGroupsUseCase {

    /// 돌려줄 그룹.
    let groups: [GroupSummary]
}

// MARK: - FetchMyGroupsUseCase

extension StubFetchMyGroupsUseCase: FetchMyGroupsUseCase {

    /// 받아 둔 그룹을 돌려준다.
    nonisolated func execute() async throws -> [GroupSummary] {
        self.groups
    }
}
