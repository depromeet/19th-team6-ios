import Foundation

import ShouldIBuyDomain

// MARK: - ShouldIBuyCloseVoteDraft

/// 투표를 마감하기 전에 고르는 결정과 멤버들에게 남길 한마디다.
struct ShouldIBuyCloseVoteDraft {

    /// 이 투표에서 선택할 수 있는 결정이다.
    let options: [Option]

    /// 고른 결정이다. 처음 열었을 때는 `nil`이다.
    private(set) var outcome: Vote.Decision.Outcome?

    /// 멤버들에게 남길 한마디다.
    private(set) var message = ""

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

    /// 한마디를 `message`로 바꾼다. 최대 글자 수를 넘으면 받지 않고 이전 한마디를 둔다.
    mutating func updateMessage(_ message: String) {
        guard message.count <= ShouldIBuyPolicy.maximumCloseMessageLength else {
            return
        }

        self.message = message
    }

    /// 마감 요청으로 보낼 결정이다. 고르기 전이면 `nil`이다. 한마디는 앞뒤 공백을 뺀다. 예: "  추천해요  " → "추천해요".
    var decision: Vote.Decision? {
        guard let outcome = self.outcome else { return nil }

        let message = self.message.trimmingCharacters(in: .whitespacesAndNewlines)
        return Vote.Decision(outcome: outcome, message: message.isEmpty ? nil : message)
    }
}

// MARK: - ShouldIBuyCloseVoteDraft.Option

extension ShouldIBuyCloseVoteDraft {

    /// 마감 시트의 선택지 하나다.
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

// MARK: - ShouldIBuyCloseVoteDraft.Option.Symbol

extension ShouldIBuyCloseVoteDraft.Option {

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
