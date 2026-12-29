import Foundation
import Testing

import FeatureUtils
import GroupDomain
@testable import ShouldIBuyCreateFeature
import ShouldIBuyDomain

// MARK: - ShouldIBuyViewModelTests

@MainActor
struct ShouldIBuyViewModelTests {

    private func makeModel(_ actions: Actions, comparison: Bool = false) -> ShouldIBuyViewModel {
        ShouldIBuyViewModel(
            comparison: comparison,
            fetchMyGroupsUseCase: actions,
            createShouldIBuyUseCase: actions,
            fetchPreviewUseCase: actions
        )
    }

    @Test func pastedProductDetails() {
        let product = ProductDraft()
        product.updatePrice("1,000 원")
        product.updatePrice("1,000~2,000원")
        #expect(product.price == 1000)
        let link = "https://link.coupang.com/a/abc"
        #expect(ProductDraft.parseLink("헤드폰 \(link) 이거 어때")?.absoluteString == link)
        #expect(ProductDraft.parseLink("example.com")?.scheme == "https")
        #expect(ProductDraft.parseLink("ftp://example.com") == nil)
    }

    @Test func insertionPreservesEndOfContent() {
        let model = self.makeModel(Actions())
        let start = String(repeating: "가", count: 198)
        model.updateContent(start + "끝")
        model.updateContent(start + "👍🏻추가끝")
        #expect(model.draft.content == start + "👍🏻끝")
        model.updateContent("앞" + model.draft.content)
        #expect(model.draft.content == start + "👍🏻끝")
    }

    @Test func sharedGroupRequest() async {
        let actions = Actions()
        let model = self.makeModel(actions)
        async let first: Void = model.loadIfNeeded()
        async let second: Void = model.loadIfNeeded()
        _ = await (first, second)
        #expect(await actions.calls == 1)
        #expect(model.groupState.value == [])
    }

    @Test func retryAfterFailure() async {
        let model = self.makeModel(Actions(failOnce: true))
        await model.loadIfNeeded()
        #expect(model.groupState.isFailed)
        #expect(model.errorMessage != nil)
        model.dismissError()
        await model.loadIfNeeded()
        #expect(model.groupState.value == [])
        #expect(model.errorMessage == nil)
    }

    @Test func membershipChangePreservesDraft() async throws {
        let model = self.makeModel(Actions())
        model.updateTitle("질문")
        model.updateContent("본문")
        model.selectDeadline(.oneDay)
        guard case let .single(item) = model.draft.products else {
            Issue.record("단일 상품이 필요합니다")
            return
        }
        item.updatePrice("100")
        #expect(!model.canPublish)
        model.selectVisibility(VoteAudience(ids: [1]))
        #expect(model.canPublish)
        #expect(await model.publish() == false)
        #expect(model.draft.title == "질문")
        #expect(model.draft.visibility.ids.isEmpty)
        #expect(!model.isPublishing)
        #expect(model.groupState.isFailed)
        await model.loadIfNeeded()
        #expect(model.groupState.value == [])
    }
}

// MARK: - Actions

private actor Actions: FetchMyGroupsUseCase, CreateShouldIBuyUseCase, FetchProductPreviewUseCase {

    private(set) var calls = 0
    let failOnce: Bool

    init(failOnce: Bool = false) {
        self.failOnce = failOnce
    }

    func execute() async throws -> [GroupSummary] {
        self.calls += 1
        await Task.yield()
        if self.failOnce && self.calls == 1 { throw URLError(.timedOut) }
        return []
    }

    func execute(_ submission: VoteSubmission) async throws {
        throw VoteCreationError.membershipChanged
    }

    func execute(url: URL) async throws -> ProductPreview {
        throw URLError(.badURL)
    }
}
