// MARK: - FailureReason

/// 요청이 실패한 이유. 사용자에게 보일 안내가 달라지는 경우만 나눈다. 도메인 에러를 이 값으로 바꾸는 일은 기능이 맡는다.
public enum FailureReason: Sendable {

    /// 서버에 닿지 못했다. 인터넷 연결을 확인해야 한다.
    case disconnected

    /// 연결 말고 다른 이유로 실패했거나, 이유를 구분하지 않았다.
    case unavailable
}

// MARK: - 안내 문구

public extension FailureReason {

    /// 보던 내용을 두고 토스트로 알릴 때의 문구.
    var toastMessage: String {
        switch self {
        case .disconnected: "인터넷 연결을 확인해 주세요"
        case .unavailable: "잠시 후 다시 시도해 주세요"
        }
    }
}
