//
//  ShouldIBuySummary.swift
//  ShouldIBuyDomain
//
//  Created by 강대훈 on 12/15/26.
//

import Foundation

// MARK: - ShouldIBuyPost

/// 내가 보는 살까말까. 살까말까에 내 표와 댓글 수를 더한다.
public struct ShouldIBuySummary: Equatable, Sendable {

    /// 살까말까.
    public let shouldIBuy: ShouldIBuy

    /// 내가 고른 선택지. 투표 전이면 `nil`.
    public let myChoice: Vote.Choice?

    /// 댓글 수.
    public let commentCount: Int

    public init(shouldIBuy: ShouldIBuy, myChoice: Vote.Choice?, commentCount: Int) {
        self.shouldIBuy = shouldIBuy
        self.myChoice = myChoice
        self.commentCount = commentCount
    }
}
