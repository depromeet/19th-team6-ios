import Foundation

import ShouldIBuyDomain

// MARK: - ShouldIBuyDecisionDraft

/// 투표를 마감하기 전에 고르는 결정과 멤버들에게 남길 한마디다.
struct ShouldIBuyDecisionDraft {

    /// 이 투표에서 선택할 수 있는 결정이다.
    let options: [Option]

    /// 고른 결정이다. 처음 열었을 때는 `nil`이다.
    private(set) var outcome: Vote.Decision.Outcome?

    /// 멤버들에게 남길 한마디다.
    var message = ""

    /// 단품은 샀어요, A/B는 상품별로 샀어요 선택지를 만든다. 안 샀어요는 공통으로 넣는다.
    @MainActor
    init(kind: Vote.Kind) {
        let boughtOptions: [Option] = switch kind {
        case let .single(product):
            [Option(outcome: .bought(product.id), title: "샀어요", symbol: .like)]
        case let .choice(products):
            products.enumerated().map { index, product in
                Option(
                    outcome: .bought(product.id),
                    title: "\(ShouldIBuyOptionTabs.letter(at: index)) 샀어요",
                    symbol: .product(product.imageURLs.first)
                )
            }
        }
        self.options = boughtOptions + [Option(outcome: .notBought, title: "안 샀어요", symbol: .dislike)]
    }

    /// 이 투표에 속한 결정만 고른다.
    mutating func select(_ outcome: Vote.Decision.Outcome) {
        guard self.options.contains(where: { $0.outcome == outcome }) else {
            return
        }

        self.outcome = outcome
    }
}

// MARK: - ShouldIBuyDecisionDraft.Submission

extension ShouldIBuyDecisionDraft {

    /// 마감 요청에 보낸 결정과 실패했을 때 되돌릴 입력이다.
    struct Submission {

        /// 제출을 누를 때 입력한 값이다.
        let draft: ShouldIBuyDecisionDraft

        /// 마감 요청으로 보낼 결정이다.
        let decision: Vote.Decision

        /// 결정을 골랐을 때만 제출할 값을 만든다. "  추천해요  "는 "추천해요"로 보낸다.
        init?(_ draft: ShouldIBuyDecisionDraft) {
            guard let outcome = draft.outcome else {
                return nil
            }

            let message = draft.message.trimmingCharacters(in: .whitespacesAndNewlines)
            self.draft = draft
            self.decision = Vote.Decision(outcome: outcome, message: message.isEmpty ? nil : message)
        }
    }
}

// MARK: - ShouldIBuyDecisionDraft.Option

extension ShouldIBuyDecisionDraft {

    /// 결정 선택 시트의 선택지 하나다.
    struct Option: Identifiable {

        /// 이 항목을 고르면 남길 결정이다.
        let outcome: Vote.Decision.Outcome

        /// 선택지에 보일 문구다. 예: "A 샀어요".
        let title: String

        /// 선택지 앞에 보일 그림이다.
        let symbol: Symbol

        /// 상품별 구매 결정과 구매하지 않은 결정을 구분하는 식별자다.
        var id: String {
            switch self.outcome {
            case let .bought(productID): "bought-\(productID)"
            case .notBought: "notBought"
            }
        }
    }
}

// MARK: - ShouldIBuyDecisionDraft.Option.Symbol

extension ShouldIBuyDecisionDraft.Option {

    /// 결정 선택지 앞에 보일 그림이다.
    enum Symbol {

        /// 단품을 샀을 때 보이는 엄지 위 아이콘이다.
        case like

        /// 안 샀을 때 보이는 엄지 아래 아이콘이다.
        case dislike

        /// A/B에서 고른 상품의 사진이다. 사진이 없으면 `nil`이다.
        case product(URL?)
    }
}
