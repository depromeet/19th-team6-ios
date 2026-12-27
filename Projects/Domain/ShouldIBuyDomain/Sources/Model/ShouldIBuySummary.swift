import Foundation

// MARK: - ShouldIBuySummary

/// 내가 보는 살까말까. 살까말까에 내 표와 댓글 수를 더한다.
public struct ShouldIBuySummary: Equatable, Sendable {

    /// 살까말까.
    public let shouldIBuy: ShouldIBuy

    /// 작성자 본인의 글은 내 고민 탭에만 표시한다.
    public let isMine: Bool

    /// 내가 고른 선택지. 투표 전이면 `nil`.
    public let myChoice: Vote.Choice?

    /// 댓글 수.
    public let commentCount: Int

    public init(shouldIBuy: ShouldIBuy, isMine: Bool = false, myChoice: Vote.Choice?, commentCount: Int) {
        self.shouldIBuy = shouldIBuy
        self.isMine = isMine
        self.myChoice = myChoice
        self.commentCount = commentCount
    }
}
