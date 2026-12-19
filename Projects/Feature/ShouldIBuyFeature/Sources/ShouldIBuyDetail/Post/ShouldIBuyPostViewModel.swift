import Combine
import Foundation
import Observation

import FeatureUtils
import ShouldIBuyDomain
import UserDomain

// MARK: - ShouldIBuyPostViewModel

/// 살까말까 상세 화면의 글 영역(글쓴이, 상품, 투표)의 상태와 사용자 액션을 담당한다.
@MainActor
@Observable
final class ShouldIBuyPostViewModel {

    /// 구독으로 받은 살까말까. 불러오기 전이면 `nil`이다.
    private(set) var summary: ShouldIBuySummary?

    /// 글쓴이 프로필. 불러오기 전이거나 가져오지 못했으면 `nil`이다.
    private(set) var author: UserProfile?

    /// A/B에서 지금 보는 상품. A/B가 아니면 `nil`이다.
    private(set) var currentOption: Vote.Product.ID?

    /// Combine 구독.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 보여 줄 살까말까의 식별자.
    private let id: ShouldIBuy.ID

    /// 살까말까 하나를 구독하는 UseCase.
    private let observeSummary: any ObserveSummaryUseCase

    /// 살까말까 하나를 다시 받아 오는 UseCase.
    private let refreshSummary: any RefreshSummaryUseCase

    /// 투표 버튼의 투표 정책(투표, 취소, 반대 투표)을 가진 UseCase.
    private let vote: any VoteUseCase

    /// 글쓴이의 프로필을 가져오는 UseCase.
    private let fetchUserProfile: any FetchUserProfileUseCase

    /// 식별자와 UseCase를 받아 만든다.
    init(
        id: ShouldIBuy.ID,
        observeSummary: any ObserveSummaryUseCase,
        refreshSummary: any RefreshSummaryUseCase,
        vote: any VoteUseCase,
        fetchUserProfile: any FetchUserProfileUseCase
    ) {
        self.id = id
        self.observeSummary = observeSummary
        self.refreshSummary = refreshSummary
        self.vote = vote
        self.fetchUserProfile = fetchUserProfile
    }
}

// MARK: - 불러오기

extension ShouldIBuyPostViewModel {

    /// 살까말까를 다시 받아 오게 하고, 글쓴이가 아직 없으면 가져온다. 살까말까는 구독으로 받는다.
    func reload() async {
        // TODO: 서버 도입 후 조회마다 실패 처리하기 (공통 에러 처리 논의 필요). 지금은 실패하면 기존 값을 유지한다.
        try? await self.refreshSummary.execute(id: self.id)
        await self.loadAuthorIfNeeded()
    }

    /// 글쓴이가 없을 때만 가져온다. 글쓴이 ID는 구독 반영과 무관하게 저장소의 지금 값에서 읽는다.
    private func loadAuthorIfNeeded() async {
        guard self.author == nil else { return }

        guard let authorID = await self.currentSummary()?.shouldIBuy.authorID else { return }

        // TODO: 서버 도입 후 조회마다 실패 처리하기 (공통 에러 처리 논의 필요). 지금은 실패하면 다음 새로고침에서 다시 가져온다.
        self.author = await (try? self.fetchUserProfile.execute(id: authorID)) ?? nil
    }

    /// 저장소에 있는 살까말까의 지금 값. 없으면 `nil`이다.
    private func currentSummary() async -> ShouldIBuySummary? {
        for await summary in self.observeSummary.execute(id: self.id).first().values {
            return summary
        }
        
        return nil
    }

    /// 살까말까 구독을 시작한다. 이미 구독 중이면 아무것도 하지 않는다. 목록에서 사라진 경우는 지금 단계에서 다루지 않고 마지막 값을 유지한다.
    func bind() {
        guard self.cancellables.isEmpty else { return }

        self.observeSummary.execute(id: self.id)
            .receive(on: DispatchQueue.main)
            .compactMap { $0 }
            .sink { [weak self] summary in
                self?.didReceiveSummary(summary)
            }
            .store(in: &self.cancellables)
    }

    /// 구독으로 받은 살까말까를 반영한다. A/B면 처음 한 번 첫 상품을 고른다.
    private func didReceiveSummary(_ summary: ShouldIBuySummary) {
        self.summary = summary
        if case let .choice(products) = summary.shouldIBuy.vote.kind {
            self.currentOption = self.currentOption ?? products.first?.id
        }
    }
}

// MARK: - 화면 정책

extension ShouldIBuyPostViewModel {

    /// 투표 선택지(사 / 사지마, A / B)를 고른다.
    /// 투표인지 취소인지 바꾸기인지는 UseCase가 정한다. 판단 기준으로 지금 보고 있는 내 투표를 넘긴다.
    /// 결과는 구독으로 받아 그룹 홈과 같은 값을 보고, 실패하면 아무것도 바꾸지 않는다.
    func selectVoteOption(_ choice: Vote.Choice) async {
        guard let summary = self.summary else { return }

        // TODO: 서버 도입 후 투표 실패를 사용자에게 알리기 (공통 에러 처리 논의 필요). 지금은 실패하면 아무것도 바꾸지 않는다.
        try? await self.vote.execute(id: self.id, choice: choice, currentChoice: summary.myChoice)
    }

    /// A/B 중 지금 보는 상품을 바꾼다. 투표와는 무관하다. 단품 투표에서는 아무것도 하지 않는다.
    func changeCurrentOption(_ option: Vote.Product.ID) {
        guard self.currentOption != nil else { return }

        self.currentOption = option
    }
}

// MARK: - 표시 값

extension ShouldIBuyPostViewModel {

    /// 댓글 수. 불러오기 전이면 0이다.
    var commentCount: Int {
        self.summary?.commentCount ?? 0
    }

    /// 화면 위쪽 제목. 단품은 "살까말까", A/B는 "뭐살까"이고, 불러오기 전에는 "살까말까"다.
    var screenTitle: String {
        switch self.summary?.shouldIBuy.vote.kind {
        case .choice:
            "뭐살까"
        case .single, nil:
            "살까말까"
        }
    }

    /// 마감까지 남은 시간. "3시간 남음"처럼 올림해서 보여 주고, 마감했으면 `nil`이다.
    var remainingTimeText: String? {
        guard let closesAt = self.summary?.shouldIBuy.vote.closesAt else { return nil }

        return RemainingTimeFormat.text(until: closesAt)
    }
}
