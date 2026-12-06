import Foundation

// MARK: - VoteTally

/// 살까말까 글 하나의 두 선택지 득표 수와 내 선택. 값만 담는다.
/// 왼쪽 선택지는 사 · A, 오른쪽 선택지는 사지마 · B다.
public struct VoteTally {

    /// 왼쪽 선택지(사 · A)의 득표 수. 내 표가 있으면 포함한다.
    public var leftCount: Int

    /// 오른쪽 선택지(사지마 · B)의 득표 수. 내 표가 있으면 포함한다.
    public var rightCount: Int

    /// 내가 고른 선택지. 투표 전이면 `nil`.
    public var myChoice: Choice?

    /// 득표 수와 내 선택으로 만든다. 내 선택이 있으면 그 선택지의 득표 수에 내 표가 들어 있어야 한다.
    public init(leftCount: Int, rightCount: Int, myChoice: Choice? = nil) {
        self.leftCount = leftCount
        self.rightCount = rightCount
        self.myChoice = myChoice
    }
}

// MARK: - Equatable

extension VoteTally: Equatable {}

// MARK: - Sendable

extension VoteTally: Sendable {}

// MARK: - VoteTally.Choice

public extension VoteTally {

    /// 투표 선택지.
    enum Choice {

        /// 왼쪽 선택지. 단품 투표의 '사', A/B 투표의 'A'.
        case left

        /// 오른쪽 선택지. 단품 투표의 '사지마', A/B 투표의 'B'.
        case right
    }
}

// MARK: - VoteTally.Choice + Equatable

extension VoteTally.Choice: Equatable {}

// MARK: - VoteTally.Choice + Sendable

extension VoteTally.Choice: Sendable {}
