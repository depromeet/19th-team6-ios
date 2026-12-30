// MARK: - VoteCreationError

/// 다시 시도하기 전에 공개 대상을 고쳐야 하는 경우다.
public enum VoteCreationError: Error {

    case membershipChanged
    case confirmationUnavailable
}

// MARK: - VoteCreationRepository

/// 작성은 목록과 독립적으로 서버에 연결할 수 있다.
public protocol VoteCreationRepository: Sendable {

    /// 투표를 등록하고 갱신된 목록을 발행한다.
    func create(_ submission: VoteSubmission) async throws
}
