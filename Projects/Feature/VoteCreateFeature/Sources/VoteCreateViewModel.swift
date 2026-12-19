import Foundation
import Observation

import GroupDomain
import ShouldIBuyDomain

// MARK: - VoteCreateViewModel

/// 새 투표 한 건의 작성과 등록을 담당한다.
@MainActor
@Observable
public final class VoteCreateViewModel: Identifiable {

    /// 목록에서 보일 질문이다.
    private(set) var title = ""
    /// 질문 아래에 덧붙이는 설명이다.
    private(set) var content = ""
    /// 구매를 고민 중인 상품이다.
    private(set) var product = ProductDraft()
    /// 현재 공개할 수 있는 그룹이다.
    private(set) var groups: [GroupSummary] = []
    /// 사용자가 확정한 공개 대상이다.
    private(set) var visibility = VoteVisibility()
    /// 이번 글에서 설정하기를 누르기 전에는 nil이다.
    private(set) var deadline: VoteDeadline?
    /// 중복 등록을 막는다.
    private(set) var isPublishing = false
    /// 최초 조회가 실패하면 다시 시도할 수 있다.
    private var hasLoaded = false
    /// 공개 대상을 조회한다.
    @ObservationIgnored private let fetchMyGroups: any FetchMyGroupsUseCase
    /// 입력한 상품을 등록한다.
    @ObservationIgnored private let createShouldIBuy: any CreateShouldIBuyUseCase

    /// 링크 편집 시트가 사용하는 조회 규약이다.
    @ObservationIgnored private let fetchPreview: any FetchProductPreviewUseCase

    /// 앱과 데모에서 같은 방식으로 작성 상태를 만든다.
    public init(fetchMyGroups: any FetchMyGroupsUseCase, createShouldIBuy: any CreateShouldIBuyUseCase,
                fetchPreview: any FetchProductPreviewUseCase) {
        self.fetchPreview = fetchPreview
        self.fetchMyGroups = fetchMyGroups
        self.createShouldIBuy = createShouldIBuy
    }
}

// MARK: - 작성

extension VoteCreateViewModel {

    /// 공개할 수 있는 그룹만 조회하고 이번 글의 선택은 유지한다.
    func loadIfNeeded() async throws {
        guard !self.hasLoaded else {
            return
        }
        self.hasLoaded = true
        do {
            self.groups = try await self.fetchMyGroups.execute()
        } catch {
            self.hasLoaded = false
            throw error
        }
    }

    /// 작성 화면을 닫을 때 잃게 되는 입력이나 확정한 설정이 있는지 확인한다.
    var hasDraft: Bool {
        let fields = [self.title, self.content, self.product.name, self.product.link]
        return fields.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            || !self.product.photos.isEmpty || self.product.price != nil
            || self.visibility.isValid || self.deadline != nil
    }

    /// 제목 입력을 반영한다.
    func updateTitle(_ value: String) { self.title = value }

    /// 본문은 한글과 이모지를 글자 단위로 제한한다.
    func updateContent(_ value: String) { self.content = VoteCreatePolicy.limitedContent(value) }

    /// 입력한 금액에서 숫자만 남긴다. 예를 들어 1,000원은 1000이 된다.
    func updatePrice(_ value: String) {
        let digits = value.filter { $0.isASCII && $0.isNumber }
        if digits.isEmpty || Int(digits) != nil { self.product.price = Int(digits) }
    }

    /// 상품명은 비워 둘 수 있다.
    func updateProductName(_ value: String) { self.product.name = value }

    /// 시트를 다시 열 때마다 확정된 주소로 시작한다.
    func makeLinkEditor() -> ProductLinkViewModel {
        ProductLinkViewModel(value: self.product.link, fetchPreview: self.fetchPreview)
    }

    /// 시트에서 확정한 주소만 반영한다.
    func updateLink(_ value: String) { self.product.link = value }

    /// 남은 자리만큼 선택한 순서대로 추가한다.
    func addPhotos(_ photos: [Data]) {
        self.product.photos.append(contentsOf: photos.prefix(VoteCreatePolicy.photoLimit - self.product.photos.count))
    }

    /// 삭제한 사진 뒤의 사진을 앞으로 당긴다.
    func removePhoto(at index: Int) {
        guard self.product.photos.indices.contains(index) else {
            return
        }
        self.product.photos.remove(at: index)
    }

    /// 현재 작성 중인 글에만 공개 범위를 적용한다.
    func selectVisibility(_ value: VoteVisibility) {
        self.visibility = value
    }

    /// 마감 시각은 등록할 때 계산한다.
    func selectDeadline(_ value: VoteDeadline) { self.deadline = value }

    /// 목록 순서로 대표 그룹을 정한다.
    private var selectedGroups: [GroupSummary] { self.groups.filter { self.visibility.ids.contains($0.id) } }

    /// 여러 그룹은 첫 이름과 나머지 개수로 요약한다.
    var visibilityTitle: String {
        let selected = self.selectedGroups
        var names: [String] = []
        if let first = selected.first {
            names.append(first.name + (selected.count > 1 ? " 외 \(selected.count - 1)개" : ""))
        }
        if self.visibility.community { names.append("커뮤니티") }
        return names.isEmpty ? "범위를 선택해주세요" : names.joined(separator: ", ")
    }
}

// MARK: - 등록

extension VoteCreateViewModel {

    /// 버튼 활성화와 등록 요청에 동일한 도메인 검증을 적용한다.
    var canPublish: Bool { !self.isPublishing && self.submission != nil }

    /// 현재 입력을 단일 상품 투표로 변환한다. 미완성 입력은 등록할 수 없다.
    private var submission: VoteSubmission? {
        guard let deadline = self.deadline, let price = self.product.price,
              self.product.link.isEmpty || self.product.url != nil else {
            return nil
        }
        return VoteSubmission(title: self.title, content: self.content, photos: self.product.photos,
                              productName: self.product.name, price: price, link: self.product.url,
                              groups: Dictionary(uniqueKeysWithValues: self.selectedGroups.map { ($0.id, $0.name) }),
                              community: self.visibility.community, duration: deadline)
    }

    /// 버튼을 연속으로 눌러도 한 번만 등록한다.
    func publish() async throws -> ShouldIBuyPost? {
        guard !self.isPublishing, let submission = self.submission else {
            return nil
        }
        self.isPublishing = true
        defer { self.isPublishing = false }
        return try await self.createShouldIBuy.execute(submission)
    }
}
