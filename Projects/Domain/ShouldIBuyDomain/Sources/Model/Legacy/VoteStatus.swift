import Foundation

// MARK: - VoteStatus (제거 예정)

/// 살까말까 글 하나의 두 선택지 득표 수와 내 선택.
/// 첫 번째 선택지는 사 · A, 두 번째 선택지는 사지마 · B다.
public struct VoteStatus: Equatable, Sendable {

    /// 첫 번째 선택지(사 · A)의 득표 수. 내 표가 있으면 포함한다.
    public let firstCount: Int

    /// 두 번째 선택지(사지마 · B)의 득표 수. 내 표가 있으면 포함한다.
    public let secondCount: Int

    /// 내가 고른 선택지. 투표 전이면 `nil`.
    public let myChoice: Choice?

    /// 득표 수와 내 선택으로 만든다. 내 선택이 있으면 그 선택지의 득표 수에 내 표가 들어 있어야 한다.
    public init(firstCount: Int, secondCount: Int, myChoice: Choice? = nil) {
        self.firstCount = firstCount
        self.secondCount = secondCount
        self.myChoice = myChoice
    }
}

// MARK: - VoteStatus.Choice

public extension VoteStatus {

    /// 투표 선택지.
    enum Choice: Equatable, Sendable {

        /// 첫 번째 선택지. 단품 투표의 '사', A/B 투표의 'A'.
        case first

        /// 두 번째 선택지. 단품 투표의 '사지마', A/B 투표의 'B'.
        case second
    }
}
