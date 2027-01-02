import Foundation
import Observation

import FeatureUtils
import FoundationExtension
import GroupDomain
import ShouldIBuyDomain

// MARK: - ShouldIBuyViewModel

/// 새 투표 한 건의 작성과 등록을 담당한다.
@MainActor
@Observable
public final class ShouldIBuyViewModel: Identifiable {

    /// 이번 작성 화면에서 편집한 값이다.
    private(set) var draft = VoteDraft()
    /// 조회 중과 참여 중인 그룹이 없는 경우를 구분한다.
    private(set) var groupState: LoadState<[GroupSummary]> = .loading
    @ObservationIgnored private var groupTask: Task<Void, Never>?
    private(set) var errorMessage: String?
    private(set) var isPublishing = false
    /// 공개 대상을 조회한다.
    @ObservationIgnored private let fetchMyGroupsUseCase: any FetchMyGroupsUseCase
    /// 입력한 상품을 등록한다.
    @ObservationIgnored private let createShouldIBuyUseCase: any CreateShouldIBuyUseCase

    /// 링크 편집 시트가 사용하는 조회 규약이다.
    @ObservationIgnored private let fetchPreviewUseCase: any FetchProductPreviewUseCase

    /// 앱과 데모에서 같은 방식으로 작성 상태를 만든다.
    public init(
        comparison: Bool,
        fetchMyGroupsUseCase: any FetchMyGroupsUseCase,
        createShouldIBuyUseCase: any CreateShouldIBuyUseCase,
        fetchPreviewUseCase: any FetchProductPreviewUseCase
    ) {
        self.fetchPreviewUseCase = fetchPreviewUseCase
        self.fetchMyGroupsUseCase = fetchMyGroupsUseCase
        self.createShouldIBuyUseCase = createShouldIBuyUseCase
        if comparison {
            self.draft.products = .comparison(a: ProductDraft(), b: ProductDraft())
        }
    }
}

// MARK: - 작성

extension ShouldIBuyViewModel {

    /// 최초 조회와 공개 범위 버튼이 같은 요청의 결과를 기다린다.
    func loadIfNeeded() async {
        guard self.groupState.value == nil else { return }
        if let groupTask {
            await groupTask.value
            return
        }

        self.groupState.startLoading()
        let task = Task {
            defer { self.groupTask = nil }
            do {
                let groups = try await self.fetchMyGroupsUseCase.execute()
                self.groupState.receive(groups)
            } catch {
                self.groupState.fail()
                self.errorMessage = "그룹을 불러오지 못했어요. 공개범위를 다시 눌러주세요."
            }
        }
        self.groupTask = task
        await task.value
    }

    func dismissError() {
        self.errorMessage = nil
    }

    /// 제목 입력을 반영한다.
    func updateTitle(_ value: String) {
        self.draft.title = TextInputLimit.apply(
            value,
            previous: self.draft.title,
            limit: VoteCreatePolicy.titleLimit
        )
    }

    /// 본문은 한글과 이모지를 글자 단위로 제한한다.
    func updateContent(_ value: String) {
        self.draft.content = TextInputLimit.apply(
            value, previous: self.draft.content, limit: VoteCreatePolicy.contentLimit
        )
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
    private var selectedGroups: [GroupSummary] {
        (self.groupState.value ?? []).filter { self.draft.visibility.ids.contains($0.id) }
    }

    /// 여러 그룹은 첫 이름과 나머지 개수로 요약한다.
    var visibilityTitle: String {
        if case .loading = self.groupState { return "그룹을 불러오는 중이에요" }
        if self.groupState.isFailed { return "다시 불러오기" }
        let selected = self.selectedGroups.map(\.name) + (self.draft.visibility.community ? ["커뮤니티"] : [])
        guard let first = selected.first else { return "범위를 선택해주세요" }
        return selected.count > 1 ? "\(first) 외 \(selected.count - 1)개" : first
    }
}

// MARK: - 등록

extension ShouldIBuyViewModel {

    /// 등록 중에는 추가 요청을 받지 않는다.
    var canPublish: Bool { !self.isPublishing && self.draft.makeSubmission() != nil }

    /// 선택한 기간을 포함한 등록 요청을 만든다.
    func publish() async -> Bool {
        guard !self.isPublishing, let submission = self.draft.makeSubmission() else {
            return false
        }

        self.isPublishing = true
        defer { self.isPublishing = false }
        do {
            try await self.createShouldIBuyUseCase.execute(submission)
            return true
        } catch VoteCreationError.membershipChanged {
            self.draft.visibility = VoteAudience()
            self.groupState = .failed(.unavailable)
            self.errorMessage = "참여 중인 그룹이 변경됐어요. 공개범위를 다시 선택해주세요."
        } catch VoteCreationError.confirmationUnavailable {
            self.errorMessage = "등록 결과를 확인하지 못했어요. 다시 올리기 전에 그룹 채팅방을 확인해주세요."
        } catch {
            self.errorMessage = "투표를 올리지 못했어요. 다시 시도해주세요."
        }
        return false
    }
}
