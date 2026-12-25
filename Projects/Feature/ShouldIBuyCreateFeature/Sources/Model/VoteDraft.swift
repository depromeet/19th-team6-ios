import Foundation

import ShouldIBuyDomain

/// 미완성 입력을 보관하고 등록할 때만 도메인 모델로 변환한다.
@MainActor
struct VoteDraft {

    /// 목록에서 보일 질문이다.
    var title = ""
    /// 질문 아래에 덧붙이는 설명이다.
    var content = ""
    /// 단일 상품과 두 상품 비교를 구분한다.
    var products: Products = .single(ProductDraft())

    /// 비교 상품은 선택 순서가 바뀌어도 각각의 자리를 유지한다.
    @MainActor
    enum Products {

        case single(ProductDraft)
        case comparison(a: ProductDraft, b: ProductDraft)

        /// 어느 한쪽에만 입력해도 이탈 전에 확인한다.
        var isEmpty: Bool {
            switch self {
            case let .single(product): product.isEmpty
            case let .comparison(a, b): a.isEmpty && b.isEmpty
            }
        }
    }

    /// 사용자가 확정한 공개 대상이다.
    var visibility = VoteAudience()
    /// 이번 글에서 설정하기를 누르기 전에는 nil이다.
    var deadline: VoteDuration?

    /// 작성 화면을 닫을 때 잃게 되는 입력이나 확정한 설정이 있는지 확인한다.
    var hasDraft: Bool {
        let hasText = [self.title, self.content].contains { !$0.allSatisfy(\.isWhitespace) }
        return hasText || !self.products.isEmpty || self.visibility.isValid || self.deadline != nil
    }

    /// 미선택 상태와 잘못된 링크를 걸러내고 확정된 입력만 전달한다.
    private var inputs: (product: ProductDraft, price: Int, duration: VoteDuration, link: URL?)? {
        // TODO: 비교 투표 등록을 연결할 때 두 상품을 함께 검증한다.
        guard case let .single(product) = self.products else { return nil }
        let url = product.url
        guard let deadline = self.deadline, let price = product.price,
              product.link.isEmpty || url != nil else {
            return nil
        }

        return (product, price, deadline, url)
    }

    /// 입력을 마쳤는지 검사할 때는 등록 시각을 만들지 않는다.
    var isReady: Bool {
        guard let inputs else {
            return false
        }

        return VoteSubmission.isValid(
            title: self.title,
            content: self.content,
            price: inputs.price,
            audience: self.visibility
        )
    }

    /// 제목과 상품명 양끝 공백을 정리하고 빈 상품명은 생략한다.
    func makeSubmission() -> VoteSubmission? {
        guard let inputs else {
            return nil
        }

        let name = inputs.product.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return VoteSubmission(title: self.title.trimmingCharacters(in: .whitespacesAndNewlines),
                              content: self.content, photos: inputs.product.photos,
                              productName: name.isEmpty ? nil : name, price: inputs.price,
                              link: inputs.link, audience: self.visibility, duration: inputs.duration)
    }
}
