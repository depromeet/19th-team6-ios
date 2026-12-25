import Foundation
import Observation

import GroupDomain
import ShouldIBuyDomain

// MARK: - ShouldIBuyViewModel

/// 새 투표 한 건의 작성과 등록을 담당한다.
@MainActor
@Observable
public final class ShouldIBuyViewModel: Identifiable {

    /// 이번 작성 화면에서 편집한 값이다.
    private(set) var draft = VoteDraft()
    /// 시트를 닫으면 확정하지 않은 편집 내용을 버린다.
    var linkEditor: ProductLinkViewModel?
    /// 현재 공개할 수 있는 그룹이다.
    private(set) var groups: [GroupSummary] = []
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

extension ShouldIBuyViewModel {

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

    /// 제목 입력을 반영한다.
    func updateTitle(_ value: String) { self.draft.title = value }

    /// 본문은 한글과 이모지를 글자 단위로 제한한다.
    func updateContent(_ value: String) { self.draft.content = VoteCreatePolicy.limitedContent(value) }

    /// 입력한 금액에서 숫자만 남긴다. 예를 들어 1,000원은 1000이 된다.
    func updatePrice(_ value: String) {
        let digits = value.filter { $0.isASCII && $0.isNumber }
        if digits.isEmpty || Int(digits) != nil { self.draft.product.price = Int(digits) }
    }

    /// 상품명은 비워 둘 수 있다.
    func updateProductName(_ value: String) { self.draft.product.name = value }

    /// 시트를 다시 열 때마다 확정된 주소로 시작한다.
    func openLinkEditor() {
        self.linkEditor = ProductLinkViewModel(value: self.draft.product.link, fetchPreview: self.fetchPreview)
    }

    /// 시트에서 확정한 주소만 반영한다.
    func updateLink(_ value: String) { self.draft.product.link = value }

    /// 남은 자리만큼 선택한 순서대로 추가한다.
    func addPhotos(_ photos: [Data]) {
        self.draft.product.photos
            .append(contentsOf: photos.prefix(VoteCreatePolicy.photoLimit - self.draft.product.photos.count))
    }

    /// 삭제한 사진 뒤의 사진을 앞으로 당긴다.
    func removePhoto(at index: Int) {
        guard self.draft.product.photos.indices.contains(index) else {
            return
        }
        self.draft.product.photos.remove(at: index)
    }

    /// 현재 작성 중인 글에만 공개 범위를 적용한다.
    func selectVisibility(_ value: VoteAudience) {
        self.draft.visibility = value
    }

    /// 선택한 투표 기간을 임시 저장한다.
    func selectDeadline(_ value: VoteDuration) { self.draft.deadline = value }

    /// 목록 순서로 대표 그룹을 정한다.
    private var selectedGroups: [GroupSummary] { self.groups.filter { self.draft.visibility.ids.contains($0.id) } }

    /// 여러 그룹은 첫 이름과 나머지 개수로 요약한다.
    var visibilityTitle: String {
        let selected = self.selectedGroups
        var names: [String] = []
        if let first = selected.first {
            names.append(first.name + (selected.count > 1 ? " 외 \(selected.count - 1)개" : ""))
        }
        if self.draft.visibility.community { names.append("커뮤니티") }
        return names.isEmpty ? "범위를 선택해주세요" : names.joined(separator: ", ")
    }
}

// MARK: - 등록

extension ShouldIBuyViewModel {

    /// 등록 중에는 추가 요청을 받지 않는다.
    var canPublish: Bool { !self.isPublishing && self.draft.isReady }

    /// 선택한 기간을 포함한 등록 요청을 만든다.
    func publish() async throws -> Bool {
        guard !self.isPublishing, let submission = self.draft.makeSubmission() else {
            return false
        }

        self.isPublishing = true
        defer { self.isPublishing = false }
        try await self.createShouldIBuy.execute(submission)
        return true
    }
}
