import Foundation
import Observation

import ShouldIBuyDomain

// MARK: - ShouldIBuyComposeViewModel

/// 작성 데이터, 유형 전환 및 투표 등록을 관리합니다.
@MainActor
@Observable
public final class ShouldIBuyComposeViewModel {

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
    @ObservationIgnored private let registerShouldIBuyPoll: any RegisterShouldIBuyPollUseCase

    /// 화면에서 편집하는 투표 데이터입니다.
    var pollDraft = ShouldIBuyPollDraft()

    /// 최대 글자 수를 적용한 본문입니다.
    var pollDescriptionText: String {
        get { self.pollDraft.pollDescription }
        set { self.pollDraft.pollDescription = String(newValue.prefix(ShouldIBuyComposePolicy.pollDescriptionLimit)) }
    }

    /// 확인을 기다리는 작성 유형입니다.
    private(set) var pendingPollFormat: ShouldIBuyPollFormat?

    /// 비동기 사진 작업이 속한 작성본을 구분합니다.
    private(set) var pollDraftID = UUID()

    /// 화면이 표시한 후 닫을 수 있는 안내입니다.
    var notice: Notice?

    /// 투표를 등록 중인지 나타냅니다.
    private(set) var isRegisteringPoll = false

    /// 현재 작성본에서 불러오는 사진을 구분합니다.
    private var loadingProductPhotoSlots: Set<ShouldIBuyProductPhotoSlot> = []

    /// 등록 버튼을 누를 수 있는 상태입니다.
    var canRegisterPoll: Bool {
        self.pollDraft.selectedDeadlineOption != nil
            && !self.pollDraft.pollTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && (!self.pollDraft.selectedGroupIDs.isEmpty || self.pollDraft.sharesToCommunity)
            && !self.isRegisteringPoll
            && self.loadingProductPhotoSlots.isEmpty
            && self.pendingPollFormat == nil
            && self.notice != .saved
    }

    /// 작성 기능에 등록 구현을 전달합니다.
    public init(registerShouldIBuyPoll: any RegisterShouldIBuyPollUseCase) {
        self.registerShouldIBuyPoll = registerShouldIBuyPoll
    }

    /// 비어 있으면 유형을 바로 바꾸고, 입력이 있으면 확인을 기다립니다.
    func pollFormatButtonDidTap(_ pollFormat: ShouldIBuyPollFormat) {
        guard self.pendingPollFormat == nil, self.pollDraft.pollFormat != pollFormat,
              !self.isRegisteringPoll else { return }
        if self.pollDraft.hasDiscardablePollInput || !self.loadingProductPhotoSlots.isEmpty {
            self.pendingPollFormat = pollFormat
        } else {
            self.changePollFormat(to: pollFormat)
        }
    }

    /// 기존 유형과 작성 데이터를 유지합니다.
    func cancelPollFormatChangeButtonDidTap() {
        self.pendingPollFormat = nil
    }

    /// 작성 데이터를 초기화하고 확인한 유형으로 바꿉니다.
    func confirmPollFormatChangeButtonDidTap() {
        guard let pollFormat = self.pendingPollFormat else { return }
        self.changePollFormat(to: pollFormat)
    }

    /// 현재 작성본에 속한 사진의 불러오기 상태를 갱신합니다.
    func photoLoadingDidChange(_ isLoading: Bool, photoSlot: ShouldIBuyProductPhotoSlot, pollDraftID: UUID) {
        guard self.pollDraftID == pollDraftID else { return }
        if isLoading {
            self.loadingProductPhotoSlots.insert(photoSlot)
        } else {
            self.loadingProductPhotoSlots.remove(photoSlot)
        }
    }

    /// 현재 작성본의 사진 읽기 오류를 안내합니다.
    func photoLoadingDidFail(pollDraftID: UUID) {
        guard self.pollDraftID == pollDraftID else { return }
        self.notice = .photoFailed
    }

    /// 등록을 한 번만 요청하고 결과를 화면 상태에 반영합니다.
    func registerPollButtonDidTap() async {
        guard self.canRegisterPoll, let pollRegistrationRequest = self.makePollRegistrationRequest() else { return }
        self.isRegisteringPoll = true
        defer { self.isRegisteringPoll = false }

        do {
            try await self.registerShouldIBuyPoll.execute(pollRegistrationRequest)
            self.notice = .saved
        } catch {
            self.notice = .saveFailed
        }
    }

    /// 마감이 선택된 작성본을 등록 요청으로 변환합니다.
    private func makePollRegistrationRequest() -> ShouldIBuyPollRegistrationRequest? {
        guard let selectedDeadlineOption = self.pollDraft.selectedDeadlineOption else { return nil }
        let pollProducts: ShouldIBuyPollProducts = switch self.pollDraft.pollFormat {
        case .singleProduct:
            .singleProduct(self.pollDraft.singleProductInput.shouldIBuyProduct)
        case .productComparison:
            .productComparison(
                productA: self.pollDraft.productAInput.shouldIBuyProduct,
                productB: self.pollDraft.productBInput.shouldIBuyProduct
            )
        }
        var pollAudiences = self.pollDraft.selectedGroupIDs.sorted().map(ShouldIBuyPollAudience.group)
        if self.pollDraft.sharesToCommunity {
            pollAudiences.append(.community)
        }
        return .init(
            pollTitle: self.pollDraft.pollTitle,
            pollDescription: self.pollDraft.pollDescription,
            pollProducts: pollProducts,
            votingPeriodInSeconds: selectedDeadlineOption.seconds,
            pollAudiences: pollAudiences
        )
    }

    /// 이전 사진 작업을 무효화하고 유형을 변경합니다.
    private func changePollFormat(to pollFormat: ShouldIBuyPollFormat) {
        self.pollDraftID = UUID()
        self.loadingProductPhotoSlots.removeAll()
        self.pollDraft.reset(for: pollFormat)
        self.pendingPollFormat = nil
    }
}

// MARK: - ShouldIBuyComposeViewModel.Notice + Identifiable

extension ShouldIBuyComposeViewModel.Notice: Identifiable {

    /// 같은 유형의 안내를 식별하는 값입니다.
    var id: String { self.rawValue }
}
