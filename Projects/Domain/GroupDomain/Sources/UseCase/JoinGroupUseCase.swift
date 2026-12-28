// MARK: - JoinGroupUseCase

/// 초대코드로 그룹에 들어간다. 없는 코드면 nil이다.
public protocol JoinGroupUseCase: Sendable {

    /// 초대코드로 그룹에 들어간다. 없는 코드면 nil이다.
    func execute(inviteCode: String) async throws -> GroupSummary?
}

// MARK: - JoinGroupUseCaseImpl

/// 그룹 저장소에 요청을 전달한다.
public struct JoinGroupUseCaseImpl {

    /// 그룹을 관리하는 저장소다.
    private let repository: any GroupEntryRepository

    /// 앱 또는 데모가 공유하는 저장소를 주입받는다.
    public init(repository: any GroupEntryRepository) {
        self.repository = repository
    }
}

// MARK: - JoinGroupUseCase

extension JoinGroupUseCaseImpl: JoinGroupUseCase {

    /// 초대코드로 그룹에 들어간다. 없는 코드면 nil이다.
    public func execute(inviteCode: String) async throws -> GroupSummary? {
        try await self.repository.join(inviteCode: inviteCode)
    }
}
