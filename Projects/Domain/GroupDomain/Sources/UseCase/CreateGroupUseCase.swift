// MARK: - CreateGroupUseCase

/// 입력한 정보로 그룹을 만든다.
public protocol CreateGroupUseCase: Sendable {

    /// 입력한 정보로 그룹을 만든다.
    func execute(submission: GroupSubmission) async throws -> GroupSummary
}

// MARK: - CreateGroupUseCaseImpl

/// 그룹 저장소에 요청을 전달한다.
public struct CreateGroupUseCaseImpl {

    /// 그룹을 관리하는 저장소다.
    private let repository: any GroupEntryRepository

    /// 앱 또는 데모가 공유하는 저장소를 주입받는다.
    public init(repository: any GroupEntryRepository) {
        self.repository = repository
    }
}

// MARK: - CreateGroupUseCase

extension CreateGroupUseCaseImpl: CreateGroupUseCase {

    /// 입력한 정보로 그룹을 만든다.
    public func execute(submission: GroupSubmission) async throws -> GroupSummary {
        try await self.repository.create(submission: submission)
    }
}
