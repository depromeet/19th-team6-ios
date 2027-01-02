/// 서버에 저장된 가입 정보다. 이미 가입된 계정이면 방금 제출한 값과 다를 수 있다.
public struct SignUpRegistration: Sendable, Equatable {

    /// 그룹에 표시되는 이름이다.
    public let name: String
    /// 이벤트 알림을 받기로 했는지 나타낸다.
    public let agreesToMarketing: Bool

    /// 저장된 이름과 알림 수신 여부를 담는다.
    public init(name: String, agreesToMarketing: Bool) {
        self.name = name
        self.agreesToMarketing = agreesToMarketing
    }

    /// 제출한 이름과 알림 수신 여부가 그대로 저장됐는지 확인한다.
    public func matches(_ submission: SignUpSubmission) -> Bool {
        self.name == submission.name && self.agreesToMarketing == submission.consents.contains(.marketing)
    }
}
