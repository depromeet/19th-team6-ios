import Foundation

import GroupDomain

// MARK: - ShouldIBuySummary

/// 내가 보는 살까말까. 살까말까에 내 표, 댓글 수, 공유 그룹을 더한다.
public struct ShouldIBuySummary: Equatable, Sendable {

    /// 살까말까.
    public let shouldIBuy: ShouldIBuy

    /// 내가 쓴 글인지.
    public let isMine: Bool

    /// 내가 고른 선택지. 투표 전이면 `nil`.
    public let myChoice: Vote.Choice?

    /// 댓글 수.
    public let commentCount: Int

    /// 글이 올라온 그룹 중 작성자와 내가 함께 속한 그룹.
    /// 서버의 목록 응답에는 없어서, 이 글 하나를 따로 받아 오기 전이면 `nil`이다.
    public let sharedGroups: [GroupSummary]?

    /// 내가 보는 살까말까를 만든다.
    public init(
        shouldIBuy: ShouldIBuy,
        isMine: Bool,
        myChoice: Vote.Choice?,
        commentCount: Int,
        sharedGroups: [GroupSummary]?
    ) {
        self.shouldIBuy = shouldIBuy
        self.isMine = isMine
        self.myChoice = myChoice
        self.commentCount = commentCount
        self.sharedGroups = sharedGroups
    }
}
