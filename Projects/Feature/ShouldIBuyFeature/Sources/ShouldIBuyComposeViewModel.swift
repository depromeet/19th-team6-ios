import Foundation
import Observation

import ShouldIBuyDomain

// MARK: - ShouldIBuyComposeViewModel

/// 작성 데이터, 유형 전환 및 투표 등록을 관리합니다.
@MainActor
@Observable
final class ShouldIBuyComposeViewModel {

    /// 작성 중 사용자에게 표시할 결과입니다.
    enum Notice: String {

        /// 인메모리 등록이 끝났습니다.
        case saved

        /// 등록에 실패했습니다.
        case saveFailed

        /// 선택한 사진을 불러오지 못했습니다.
        case photoFailed

        /// 안내에 표시할 문구입니다.
        var message: String {
            switch self {
            case .saved:
                "이번 앱 실행 동안 투표를 보관해요."
            case .saveFailed:
                "투표를 저장하지 못했어요. 다시 시도해주세요."
            case .photoFailed:
                "사진을 불러오지 못했어요. 다시 선택해주세요."
            }
        }
    }

    /// 등록 요청을 처리하는 도메인 인터페이스입니다.
    private let createSubmission: any CreateShouldIBuySubmissionUseCase

    /// 화면에서 편집하는 투표 데이터입니다.
    var draft = ShouldIBuy()

    /// 최대 글자 수를 적용한 본문입니다.
    var bodyText: String {
        get { self.draft.body }
        set { self.draft.body = String(newValue.prefix(ShouldIBuy.bodyLimit)) }
    }

    /// 확인을 기다리는 작성 유형입니다.
    private(set) var pendingKind: ShouldIBuy.Kind?

    /// 비동기 사진 작업이 속한 작성본을 구분합니다.
    private(set) var draftID = UUID()

    /// 화면이 표시한 후 닫을 수 있는 안내입니다.
    var notice: Notice?

    /// 투표를 등록 중인지 나타냅니다.
    private(set) var isPublishing = false

    /// 현재 작성본에서 불러오는 사진을 구분합니다.
    private var loadingPhotos: Set<String> = []

    /// 등록 버튼을 누를 수 있는 상태입니다.
    var canPublish: Bool {
        self.draft.canPublish && !self.isPublishing && self.loadingPhotos.isEmpty
            && self.pendingKind == nil && self.notice != .saved
    }

    /// 작성 기능에 등록 구현을 전달합니다.
    init(createSubmission: any CreateShouldIBuySubmissionUseCase) {
        self.createSubmission = createSubmission
    }

    /// 비어 있으면 유형을 바로 바꾸고, 입력이 있으면 확인을 기다립니다.
    func kindButtonDidTap(_ kind: ShouldIBuy.Kind) {
        guard self.pendingKind == nil, self.draft.kind != kind, !self.isPublishing else { return }
        if self.draft.hasInputToDiscard || !self.loadingPhotos.isEmpty {
            self.pendingKind = kind
        } else {
            self.changeKind(to: kind)
        }
    }

    /// 기존 유형과 작성 데이터를 유지합니다.
    func cancelKindChangeButtonDidTap() {
        self.pendingKind = nil
    }

    /// 작성 데이터를 초기화하고 확인한 유형으로 바꿉니다.
    func confirmKindChangeButtonDidTap() {
        guard let kind = self.pendingKind else { return }
        self.changeKind(to: kind)
    }

    /// 현재 작성본에 속한 사진의 불러오기 상태를 갱신합니다.
    func photoLoadingDidChange(_ isLoading: Bool, key: String, draftID: UUID) {
        guard self.draftID == draftID else { return }
        if isLoading {
            self.loadingPhotos.insert(key)
        } else {
            self.loadingPhotos.remove(key)
        }
    }

    /// 현재 작성본의 사진 읽기 오류를 안내합니다.
    func photoLoadingDidFail(draftID: UUID) {
        guard self.draftID == draftID else { return }
        self.notice = .photoFailed
    }

    /// 등록을 한 번만 요청하고 결과를 화면 상태에 반영합니다.
    func publishButtonDidTap() async {
        guard self.canPublish else { return }
        self.isPublishing = true
        let draft = self.draft
        defer { self.isPublishing = false }

        do {
            try await self.createSubmission.execute(draft)
            self.notice = .saved
        } catch {
            self.notice = .saveFailed
        }
    }

    /// 이전 사진 작업을 무효화하고 유형을 변경합니다.
    private func changeKind(to kind: ShouldIBuy.Kind) {
        self.draftID = UUID()
        self.loadingPhotos.removeAll()
        self.draft.changeKind(to: kind)
        self.pendingKind = nil
    }
}

// MARK: - ShouldIBuyComposeViewModel.Notice + Identifiable

extension ShouldIBuyComposeViewModel.Notice: Identifiable {

    /// 같은 유형의 안내를 식별하는 값입니다.
    var id: String { self.rawValue }
}
