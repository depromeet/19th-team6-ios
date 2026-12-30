import Foundation

// MARK: - ShouldIBuySummary

/// 내가 보는 살까말까. 살까말까에 내 표와 댓글 수를 더한다.
public struct ShouldIBuySummary: Equatable, Sendable {

    /// 살까말까.
    public let shouldIBuy: ShouldIBuy

    /// 내가 쓴 글인지.
    public let isMine: Bool

    /// 내가 고른 선택지. 투표 전이면 `nil`.
    public let myChoice: Vote.Choice?

    /// 댓글 수.
    public let commentCount: Int

    /// 내가 보는 살까말까를 만든다.
    public init(shouldIBuy: ShouldIBuy, isMine: Bool, myChoice: Vote.Choice?, commentCount: Int) {
        self.shouldIBuy = shouldIBuy
        self.isMine = isMine
        self.myChoice = myChoice
        self.commentCount = commentCount
    }
}

// MARK: - 내 투표 바꾸기

public extension ShouldIBuySummary {

    /// 내 표를 `newChoice`로 옮긴 살까말까를 돌려준다. `nil`이면 표를 뺀다. 이미 그쪽이면 그대로다.
    /// 예: 사 3, 사지마 1에서 내가 고른 사를 사지마로 바꾸면 → 사 2, 사지마 2
    func changingMyChoice(to newChoice: Vote.Choice?) -> ShouldIBuySummary {
        guard newChoice != self.myChoice else { return self }

        let vote = self.shouldIBuy.vote
        var counts = vote.counts
        if let oldChoice = self.myChoice {
            counts[oldChoice, default: 0] -= 1
        }
        if let newChoice {
            counts[newChoice, default: 0] += 1
        }

        return ShouldIBuySummary(
            shouldIBuy: ShouldIBuy(
                id: self.shouldIBuy.id,
                author: self.shouldIBuy.author,
                title: self.shouldIBuy.title,
                content: self.shouldIBuy.content,
                vote: Vote(kind: vote.kind, counts: counts, closesAt: vote.closesAt, decision: vote.decision)
            ),
            isMine: self.isMine,
            myChoice: newChoice,
            commentCount: self.commentCount
        )
    }
}
