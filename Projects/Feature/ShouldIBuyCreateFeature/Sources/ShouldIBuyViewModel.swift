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
    /// 현재 공개할 수 있는 그룹이다.
    private(set) var groups: [GroupSummary] = []
    /// 중복 등록을 막는다.
    private(set) var isPublishing = false
    /// 최초 조회가 실패하면 다시 시도할 수 있다.
    private var hasLoaded = false
    /// 공개 대상을 조회한다.
    @ObservationIgnored private let fetchMyGroupsUseCase: any FetchMyGroupsUseCase
    /// 입력한 상품을 등록한다.
    @ObservationIgnored private let createShouldIBuyUseCase: any CreateShouldIBuyUseCase

    /// 링크 편집 시트가 사용하는 조회 규약이다.
    @ObservationIgnored private let fetchPreviewUseCase: any FetchProductPreviewUseCase

    /// 앱과 데모에서 같은 방식으로 작성 상태를 만든다.
    public init(fetchMyGroupsUseCase: any FetchMyGroupsUseCase, createShouldIBuyUseCase: any CreateShouldIBuyUseCase,
                fetchPreviewUseCase: any FetchProductPreviewUseCase) {
        self.fetchPreviewUseCase = fetchPreviewUseCase
        self.fetchMyGroupsUseCase = fetchMyGroupsUseCase
        self.createShouldIBuyUseCase = createShouldIBuyUseCase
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
            self.groups = try await self.fetchMyGroupsUseCase.execute()
        } catch {
            self.hasLoaded = false
            throw error
        }
    }

    /// 제목 입력을 반영한다.
    func updateTitle(_ value: String) { self.draft.title = String(value.prefix(30)) }

    /// 본문은 한글과 이모지를 글자 단위로 제한한다.
    func updateContent(_ value: String) { self.draft.content = VoteCreatePolicy.limitedContent(value) }

    /// 새 작성 화면에서 마감시간을 비워 두고 두 상품을 준비한다.
    public func startComparison() {
        guard !self.draft.hasDraft else { return }
        self.draft.products = .comparison(a: ProductDraft(), b: ProductDraft())
    }

    /// 편집 중인 상품의 확정된 주소로 시트를 연다.
    func makeLinkEditor(_ product: ProductDraft) -> ProductLinkViewModel {
        ProductLinkViewModel(value: product.link, fetchPreviewUseCase: self.fetchPreviewUseCase)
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
    var canPublish: Bool { !self.isPublishing && self.draft.makeSubmission() != nil }

    /// 선택한 기간을 포함한 등록 요청을 만든다.
    func publish() async throws -> Bool {
        guard !self.isPublishing, let submission = self.draft.makeSubmission() else {
            return false
        }

        self.isPublishing = true
        defer { self.isPublishing = false }
        do {
            try await self.createShouldIBuyUseCase.execute(submission)
        } catch VoteCreationError.membershipChanged {
            self.hasLoaded = false
            self.groups = []
            self.draft.visibility = VoteAudience()
            throw VoteCreationError.membershipChanged
        }
        return true
    }
}
