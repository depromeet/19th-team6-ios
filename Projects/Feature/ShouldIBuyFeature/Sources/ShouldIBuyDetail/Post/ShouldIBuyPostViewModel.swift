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

    /// 보여 줄 살까말까. 받기 전이면 `nil`이다.
    private(set) var summary: ShouldIBuySummary?

    /// A/B에서 지금 보는 상품. A/B가 아니면 `nil`이다.
    private(set) var currentOption: Vote.Product.ID?

    /// 보여 줄 살까말까의 식별자.
    private let id: ShouldIBuy.ID

    /// 투표 버튼의 투표 정책(투표, 취소, 반대 투표)을 가진 UseCase.
    private let vote: any VoteUseCase

    /// 결정을 남기며 투표를 마감하는 UseCase.
    private let closeVote: any CloseVoteUseCase

    /// 살까말까를 지우는 UseCase.
    private let deleteShouldIBuy: any DeleteShouldIBuyUseCase

    /// 식별자와 UseCase를 받아 만든다.
    init(
        id: ShouldIBuy.ID,
        vote: any VoteUseCase,
        closeVote: any CloseVoteUseCase,
        deleteShouldIBuy: any DeleteShouldIBuyUseCase
    ) {
        self.id = id
        self.vote = vote
        self.closeVote = closeVote
        self.deleteShouldIBuy = deleteShouldIBuy
    }
}

// MARK: - 불러오기

extension ShouldIBuyPostViewModel {

    /// 상세 화면이 받은 살까말까로 바꾼다. A/B면 처음 한 번 첫 상품을 고른다.
    func update(_ summary: ShouldIBuySummary) {
        self.summary = summary
        self.selectFirstOptionIfNeeded(summary.shouldIBuy.vote.kind)
    }

    /// A/B 투표이고 아직 보는 상품이 없으면 첫 상품을 고른다. 이미 골랐으면 그대로 둔다.
    private func selectFirstOptionIfNeeded(_ kind: Vote.Kind) {
        guard self.currentOption == nil, case let .choice(products) = kind else { return }

        self.currentOption = products.first?.id
    }
}

// MARK: - 화면 정책

extension ShouldIBuyPostViewModel {

    /// 투표 선택지(사 / 사지마, A / B)를 고른다.
    /// 투표인지 취소인지 바꾸기인지는 UseCase가 정한다. 판단 기준으로 지금 보고 있는 내 투표를 넘긴다.
    func selectVoteOption(_ choice: Vote.Choice) async {
        guard let summary = self.summary else { return }

        // TODO: 서버 도입 후 투표 실패를 사용자에게 알리기 (공통 에러 처리 논의 필요). 지금은 실패하면 아무것도 바꾸지 않는다.
        try? await self.vote.execute(id: self.id, choice: choice, currentChoice: summary.myChoice)
    }

    /// 결정을 남기며 투표를 마감한다. 결과는 구독으로 받는다.
    func closeVote(with decision: Vote.Decision) async throws {
        try await self.closeVote.execute(id: self.id, decision: decision)
    }

    /// 살까말까를 지운다.
    func delete() async throws {
        try await self.deleteShouldIBuy.execute(id: self.id)
    }

    /// A/B 중 지금 보는 상품을 바꾼다. 투표와는 무관하다. 단품 투표에서는 아무것도 하지 않는다.
    func changeCurrentOption(_ option: Vote.Product.ID) {
        guard self.currentOption != nil else { return }

        self.currentOption = option
    }
}

// MARK: - 표시 값

extension ShouldIBuyPostViewModel {

    /// 화면 위쪽 제목. 단품은 "살까말까", A/B는 "뭐살까"이고, 불러오기 전에는 "살까말까"다.
    var screenTitle: String {
        switch self.summary?.shouldIBuy.vote.kind {
        case .choice:
            "뭐살까"
        case .single, nil:
            "살까말까"
        }
    }

    /// 내 글을 관리(마감, 삭제)할 수 있는지. 내 글이고 투표가 끝나기 전일 때만 `true`다.
    func canManage(now: Date) -> Bool {
        guard let summary = self.summary else { return false }

        return summary.isMine && !summary.shouldIBuy.vote.isClosed(at: now)
    }

    /// 글 삭제 알럿의 설명. 공유 그룹을 받았으면 "공유된 방 2곳에서 모두 삭제돼요"처럼 개수를 넣고, 받기 전이면 개수를 뺀다.
    var deleteAlertMessage: String {
        guard let sharedGroups = self.summary?.sharedGroups else { return "공유된 방에서 모두 삭제돼요" }

        return "공유된 방 \(sharedGroups.count)곳에서 모두 삭제돼요"
    }

    /// 마감까지 남은 시간. "3시간 남음"처럼 올림해서 보여 주고, 마감했으면 `nil`이다.
    var remainingTimeText: String? {
        guard let vote = self.summary?.shouldIBuy.vote, !vote.isClosed(at: Date()) else { return nil }

        return RemainingTimeFormat.text(until: vote.closesAt)
    }
}
