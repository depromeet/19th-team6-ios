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

    /// 버튼 활성화와 등록 요청에 같은 검증을 사용한다.
    func makeSubmission() -> VoteSubmission? {
        guard let deadline = self.deadline else { return nil }

        let products: VoteSubmission.Products
        switch self.products {
        case let .single(product):
            guard let item = product.makeProduct() else { return nil }
            products = .single(item)
        case let .comparison(a, b):
            guard let first = a.makeProduct(), let second = b.makeProduct() else { return nil }
            products = .comparison(a: first, b: second)
        }

        return VoteSubmission(
            title: self.title.trimmingCharacters(in: .whitespacesAndNewlines),
            content: self.content,
            products: products,
            audience: self.visibility,
            duration: deadline
        )
    }
}
