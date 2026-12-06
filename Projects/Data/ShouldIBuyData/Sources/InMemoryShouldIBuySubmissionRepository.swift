import ShouldIBuyDomain

// MARK: - InMemoryShouldIBuySubmissionRepository

/// 앱이 실행되는 동안 등록한 작성 결과를 보관합니다.
public actor InMemoryShouldIBuySubmissionRepository {

    /// 등록 순서대로 보관한 작성 결과입니다.
    private var submissions: [ShouldIBuySubmission] = []

    /// 비어 있는 인메모리 저장소를 만듭니다.
    public init() {}

    /// 현재까지 등록한 내용을 반환합니다.
    public func registeredPolls() -> [ShouldIBuySubmission] {
        self.submissions
    }
}

// MARK: - ShouldIBuySubmissionRepository

extension InMemoryShouldIBuySubmissionRepository: ShouldIBuySubmissionRepository {

    /// 작성 결과를 선택한 모든 공개 대상과 함께 저장합니다.
    public func save(_ submission: ShouldIBuySubmission) {
        self.submissions.append(submission)
    }
}
