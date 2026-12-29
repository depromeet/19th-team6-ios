// MARK: - GroupJoinError

public enum GroupJoinError: Error {

    case invalidCode
}

// MARK: - GroupEntryRepository

/// 그룹을 생성하거나 가입하는 저장소 규약.
public protocol GroupEntryRepository: Sendable {

    /// 새 그룹을 만들고 내 그룹 목록에 추가한다.
    func create(submission: GroupSubmission) async throws -> GroupSummary

    /// 초대받은 그룹에 가입한다. 없는 코드는 invalidCode로 알린다.
    func join(inviteCode: String) async throws -> GroupSummary
}
