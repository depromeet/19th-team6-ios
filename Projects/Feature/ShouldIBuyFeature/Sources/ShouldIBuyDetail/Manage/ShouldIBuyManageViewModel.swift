import Foundation
import Observation

import ShouldIBuyDomain

// MARK: - ShouldIBuyManageViewModel

/// 살까말까 상세 화면의 내 글 관리(더보기 메뉴, 삭제, 결정을 남기며 마감)의 상태와 사용자 액션을 담당한다.
@MainActor
@Observable
final class ShouldIBuyManageViewModel {

    /// 지금 띄운 메뉴나 팝업. 아무것도 띄우지 않았으면 `nil`이다.
    private(set) var presentation: Presentation?

    /// 결정 선택에서 고른 결정. 고르기 전이면 `nil`이다.
    private(set) var selectedOutcome: Vote.Decision.Outcome?

    /// 결정 선택에서 멤버들에게 남길 한마디.
    var decisionMessage = ""

    /// 메뉴가 다 닫힌 뒤 띄울 화면. 없으면 `nil`이다.
    @ObservationIgnored private var pendingPresentation: Presentation?

    /// 삭제하거나 마감을 마쳐 화면을 닫을 때 부르는 동작. 상세 ViewModel이 넣어 준다.
    @ObservationIgnored var onFinish: (() -> Void)?

    /// 관리할 살까말까의 식별자.
    private let id: ShouldIBuy.ID

    /// 결정을 남기며 투표를 마감하는 UseCase.
    private let closeVote: any CloseVoteUseCase

    /// 살까말까를 지우는 UseCase.
    private let deleteShouldIBuy: any DeleteShouldIBuyUseCase

    /// 식별자와 UseCase를 받아 만든다.
    init(
        id: ShouldIBuy.ID,
        closeVote: any CloseVoteUseCase,
        deleteShouldIBuy: any DeleteShouldIBuyUseCase
    ) {
        self.id = id
        self.closeVote = closeVote
        self.deleteShouldIBuy = deleteShouldIBuy
    }
}

// MARK: - 화면 정책

extension ShouldIBuyManageViewModel {

    /// 더보기 버튼을 보일지. 내 글이고 마감 시각 전일 때만 보인다.
    func canManage(_ summary: ShouldIBuySummary, now: Date) -> Bool {
        summary.isMine && !summary.shouldIBuy.vote.isClosed(at: now)
    }

    /// 더보기 메뉴를 띄운다.
    func showMenu() {
        self.presentation = .menu
    }

    /// 더보기 메뉴를 닫고, 다 닫힌 뒤 `showPendingPresentation()`이 삭제 확인 팝업을 띄우게 한다.
    /// 메뉴가 닫히는 도중에 띄우면 팝업이 메뉴가 닫힌 뒤로 미뤄지면서 아래에서 올라오는 움직임이 붙는다.
    func askDelete() {
        self.pendingPresentation = .deleteConfirmation
        self.presentation = nil
    }

    /// 미뤄 둔 화면이 있으면 띄운다. 메뉴 시트가 다 닫힌 뒤 부른다.
    func showPendingPresentation() {
        guard let pending = self.pendingPresentation else { return }

        self.pendingPresentation = nil
        self.presentation = pending
    }

    /// 결정 선택을 띄운다. 아직 마감하지 않는다. 열 때마다 아무것도 고르지 않은 상태로 시작한다.
    func showDecision() {
        self.selectedOutcome = nil
        self.decisionMessage = ""
        self.presentation = .decision
    }

    /// 띄운 메뉴나 팝업을 닫는다. 결정 선택을 닫아도 마감하지 않고 상세 화면에 남는다.
    func dismiss() {
        self.pendingPresentation = nil
        self.presentation = nil
    }

    /// 살까말까를 지우고 화면을 닫는다.
    func delete() async {
        do {
            try await self.deleteShouldIBuy.execute(id: self.id)
            self.presentation = nil
            self.onFinish?()
        } catch {
            // TODO: 서버 도입 후 삭제 실패 시 화면 처리 정하기. 지금은 팝업만 닫는다.
            self.presentation = nil
        }
    }

    /// 결정 선택에서 결정 하나를 고른다.
    func selectOutcome(_ outcome: Vote.Decision.Outcome) {
        self.selectedOutcome = outcome
    }

    /// 고른 결정과 한마디를 남기며 투표를 마감하고 화면을 닫는다. 결정을 고르기 전이면 아무것도 하지 않는다.
    /// 한마디는 앞뒤 공백을 빼고, 비었으면 남기지 않는다.
    func closeVoteWithDecision() async {
        guard let outcome = self.selectedOutcome else { return }

        let message = self.decisionMessage.trimmingCharacters(in: .whitespacesAndNewlines)
        let decision = Vote.Decision(outcome: outcome, message: message.isEmpty ? nil : message)
        do {
            try await self.closeVote.execute(id: self.id, decision: decision)
            self.presentation = nil
            self.onFinish?()
        } catch {
            // TODO: 서버 도입 후 마감 실패 시 화면 처리 정하기. 지금은 결정 선택을 그대로 둔다.
        }
    }
}

// MARK: - 표시 값

extension ShouldIBuyManageViewModel {

    /// 결정 선택에 보여 줄 항목. 단품은 샀어요 / 안 샀어요, A/B는 A 샀어요 / B 샀어요 / 안 샀어요다.
    func decisionOptions(for kind: Vote.Kind) -> [DecisionOption] {
        let boughtOptions: [DecisionOption] = switch kind {
        case let .single(product):
            [DecisionOption(outcome: .bought(product.id), title: "샀어요", symbol: .like)]
        case let .choice(products):
            products.enumerated().map { index, product in
                DecisionOption(
                    outcome: .bought(product.id),
                    title: "\(ShouldIBuyOptionTabs.letter(at: index)) 샀어요",
                    symbol: .product(product.imageURLs.first)
                )
            }
        }
        return boughtOptions + [DecisionOption(outcome: .notBought, title: "안 샀어요", symbol: .dislike)]
    }

    /// 결정 선택의 마감하기를 누를 수 있는지. 결정을 하나 골라야 누를 수 있다.
    var canCloseVote: Bool {
        self.selectedOutcome != nil
    }
}

// MARK: - ShouldIBuyManageViewModel.Presentation

extension ShouldIBuyManageViewModel {

    /// 내 글 관리에서 띄우는 화면.
    enum Presentation: Equatable {

        /// 더보기 메뉴(수정하기, 투표 마감하기, 삭제하기, 닫기).
        case menu

        /// 삭제 확인 팝업.
        case deleteConfirmation

        /// 결정을 고르며 마감하는 시트.
        case decision
    }
}

// MARK: - ShouldIBuyManageViewModel.DecisionOption

extension ShouldIBuyManageViewModel {

    /// 결정 선택의 항목 하나.
    struct DecisionOption: Identifiable {

        /// 고르면 남길 결정.
        let outcome: Vote.Decision.Outcome

        /// 항목 글. 예: "샀어요", "A 샀어요".
        let title: String

        /// 항목 앞의 그림.
        let symbol: Symbol

        /// 항목 식별자. 결정마다 하나다.
        var id: String {
            switch self.outcome {
            case let .bought(productID):
                "bought-\(productID)"
            case .notBought:
                "notBought"
            }
        }
    }
}

// MARK: - ShouldIBuyManageViewModel.DecisionOption.Symbol

extension ShouldIBuyManageViewModel.DecisionOption {

    /// 항목 앞의 그림.
    enum Symbol {

        /// 엄지 위 아이콘. 단품의 샀어요.
        case like

        /// 엄지 아래 아이콘. 안 샀어요.
        case dislike

        /// 상품 사진. A/B의 샀어요. 사진이 없으면 `nil`이다.
        case product(URL?)
    }
}
