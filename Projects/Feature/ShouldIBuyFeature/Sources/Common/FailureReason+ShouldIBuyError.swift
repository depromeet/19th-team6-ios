import FeatureUtils
import ShouldIBuyDomain

// MARK: - FailureReason + ShouldIBuyError

public extension FailureReason {

    /// 살까말까 요청이 던진 에러에서 이유를 가려낸다. `ShouldIBuyError`가 아니면 `unavailable`이다.
    ///
    /// ```swift
    /// self.loadState.fail(FailureReason(shouldIBuy: error))
    /// ```
    init(shouldIBuy error: any Error) {
        switch error as? ShouldIBuyError {
        case .disconnected: self = .disconnected
        case .unavailable, nil: self = .unavailable
        }
    }
}
