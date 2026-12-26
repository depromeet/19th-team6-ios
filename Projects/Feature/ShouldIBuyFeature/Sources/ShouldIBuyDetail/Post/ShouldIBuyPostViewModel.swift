import Foundation
import Observation

import FeatureUtils
import ShouldIBuyDomain

// MARK: - ShouldIBuyPostViewModel

/// 살까말까 상세 화면의 글 영역(글쓴이, 상품, 투표)의 상태와 동작을 담당한다. 내 글의 마감, 삭제도 한다.
/// 메뉴, 알럿, 툴바는 모른다. 그런 화면 전환은 상세 ViewModel이 맡는다.
@MainActor
@Observable
final class ShouldIBuyPostViewModel {

    /// 보여 줄 살까말까.
    private(set) var summary: ShouldIBuySummary

    /// A/B에서 지금 보는 상품. A/B가 아니면 `nil`이다.
    private(set) var currentOption: Vote.Product.ID?

    /// 투표 버튼의 투표 정책(투표, 취소, 반대 투표)을 가진 UseCase.
    private let vote: any VoteUseCase

    /// 결정을 남기며 투표를 마감하는 UseCase.
    private let closeVote: any CloseVoteUseCase

    /// 살까말까를 지우는 UseCase.
    private let deleteShouldIBuy: any DeleteShouldIBuyUseCase

    /// 처음 받은 살까말까와 UseCase를 받아 만든다. A/B면 첫 상품을 고른 채 시작한다.
    init(
        summary: ShouldIBuySummary,
        vote: any VoteUseCase,
        closeVote: any CloseVoteUseCase,
        deleteShouldIBuy: any DeleteShouldIBuyUseCase
    ) {
        self.summary = summary
        if case let .choice(products) = summary.shouldIBuy.vote.kind {
            self.currentOption = products.first?.id
        }
        self.vote = vote
        self.closeVote = closeVote
        self.deleteShouldIBuy = deleteShouldIBuy
    }
}

// MARK: - 불러오기

extension ShouldIBuyPostViewModel {

    /// 상세 화면이 받은 살까말까로 바꾼다. 보던 상품은 그대로 둔다.
    func update(_ summary: ShouldIBuySummary) {
        self.summary = summary
    }
}

// MARK: - 화면 정책

extension ShouldIBuyPostViewModel {

    /// 투표 선택지(사 / 사지마, A / B)를 고른다.
    /// 투표인지 취소인지 바꾸기인지는 UseCase가 정한다. 판단 기준으로 지금 보고 있는 내 투표를 넘긴다.
    func selectVoteOption(_ choice: Vote.Choice) async {
        // TODO: 서버 도입 후 투표 실패를 사용자에게 알리기 (공통 에러 처리 논의 필요). 지금은 실패하면 아무것도 바꾸지 않는다.
        try? await self.vote.execute(
            id: self.summary.shouldIBuy.id,
            choice: choice,
            currentChoice: self.summary.myChoice
        )
    }

    /// 결정을 남기며 투표를 마감한다. 결과는 구독으로 받는다.
    func closeVote(with decision: Vote.Decision) async throws {
        try await self.closeVote.execute(id: self.summary.shouldIBuy.id, decision: decision)
    }

    /// 살까말까를 지운다.
    func delete() async throws {
        try await self.deleteShouldIBuy.execute(id: self.summary.shouldIBuy.id)
    }

    /// A/B 중 지금 보는 상품을 바꾼다. 투표와는 무관하다. 단품 투표에서는 아무것도 하지 않는다.
    func changeCurrentOption(_ option: Vote.Product.ID) {
        guard self.currentOption != nil else { return }

        self.currentOption = option
    }
}

// MARK: - 표시 값

extension ShouldIBuyPostViewModel {

    /// 화면 위쪽 제목. 단품은 "살까말까", A/B는 "뭐살까"다.
    var screenTitle: String {
        switch self.summary.shouldIBuy.vote.kind {
        case .choice:
            "뭐살까"
        case .single:
            "살까말까"
        }
    }

    /// 내 글을 관리(마감, 삭제)할 수 있는지. 내 글이고 투표가 끝나기 전일 때만 `true`다.
    func canManage(now: Date) -> Bool {
        self.summary.isMine && !self.summary.shouldIBuy.vote.isClosed(at: now)
    }

    /// 마감까지 남은 시간.
    var remainingTimeText: String? {
        let vote = self.summary.shouldIBuy.vote
        guard !vote.isClosed(at: Date()) else { return nil }

        return RemainingTimeFormat.text(until: vote.closesAt)
    }
}
