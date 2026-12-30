import Foundation
import Testing
import UIKit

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

    @Test func comparisonRequiresBothPhotoLoadsToFinish() async {
        let model = self.makeModel(Actions(), comparison: true)
        guard case let .comparison(a, b) = model.draft.products else {
            Issue.record("비교 상품이 필요합니다")
            return
        }
        model.updateTitle("질문")
        model.updateContent("본문")
        model.selectDeadline(.oneDay)
        await model.loadIfNeeded()
        let audience = VoteAudience(community: true)
        #expect(audience.toggling(groupID: 1).community)
        model.selectVisibility(audience)
        #expect(model.visibilityTitle == "커뮤니티")
        for product in [a, b] {
            product.updatePrice("1,000원")
            product.addPhotos([Data([1])])
            product.isLoadingPhotos = true
        }
        a.isLoadingPhotos = false
        #expect(!model.canPublish)
        #expect(await model.publish() == false)
        #expect(model.draft.visibility == audience)
        b.isLoadingPhotos = false
        #expect(model.canPublish)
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

    @Test func rejectedInputIsRemovedEvenWhenModelDoesNotChange() {
        let model = self.makeModel(Actions())
        let product = ProductDraft()
        let original = String(repeating: "가", count: 29) + "끝"
        model.updateTitle(original)
        product.updateName(original)
        let title = LimitedVoteTextField.Coordinator { value in
            model.updateTitle(value)
            return model.draft.title
        }
        let name = LimitedVoteTextField.Coordinator { value in
            product.updateName(value)
            return product.name
        }

        for coordinator in [title, name] {
            let input = UITextField()
            for index in [0, 15, 30] {
                input.text = String(original.prefix(index)) + "추가👨‍👩‍👧" + original.dropFirst(index)
                coordinator.changed(input)
                #expect(input.text == original)
            }
            input.text = String(original.dropLast()) + "새"
            coordinator.changed(input)
            #expect(input.text == String(original.dropLast()) + "새")
        }
        #expect(model.draft.title == product.name)
        #expect(product.name.hasSuffix("새"))
    }

    @Test func inputLimitsPreservePreviousValues() {
        let model = self.makeModel(Actions())
        let product = ProductDraft()
        let original = String(repeating: "가", count: 29) + "끝"
        model.updateTitle(original)
        model.updateTitle("앞" + original)
        product.updateName(original)
        product.updateName("앞" + original)
        #expect(model.draft.title == original)
        #expect(product.name == original)
        product.updatePrice("99999999")
        product.updatePrice("100000000")
        #expect(product.price == 99_999_999)
        product.addPhotos(Array(repeating: Data([1]), count: 4))
        #expect(product.photos.count == 3)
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
