import Combine
import Foundation
import Observation

import FeatureUtils
import ShouldIBuyDomain

// MARK: - ShouldIBuyPostViewModel

/// 살까말까 상세의 글 영역 ViewModel. 투표도 맡는다.
@MainActor
@Observable
final class ShouldIBuyPostViewModel {

    /// 보여 줄 살까말까. 구독으로만 받고, 받기 전이면 `nil`이다.
    private(set) var summary: ShouldIBuySummary?

    /// A/B에서 지금 보는 상품. A/B가 아니거나 글을 받기 전이면 `nil`이다.
    private(set) var currentOption: Vote.Product.ID?

    /// 살까말까 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 보여 줄 살까말까의 식별자.
    private let id: ShouldIBuy.ID

    /// 살까말까 하나를 구독하는 UseCase.
    private let observeSummaryUseCase: any ObserveSummaryUseCase

    /// 살까말까 하나를 받아 오는 UseCase.
    private let loadSummaryUseCase: any LoadSummaryUseCase

    /// 투표, 취소, 바꿔 투표 중 하나로 반영하는 UseCase.
    private let voteUseCase: any VoteUseCase

    /// 식별자와 UseCase를 받아 만들고, 살까말까 구독을 시작한다.
    init(
        id: ShouldIBuy.ID,
        observeSummaryUseCase: any ObserveSummaryUseCase,
        loadSummaryUseCase: any LoadSummaryUseCase,
        voteUseCase: any VoteUseCase
    ) {
        self.id = id
        self.observeSummaryUseCase = observeSummaryUseCase
        self.loadSummaryUseCase = loadSummaryUseCase
        self.voteUseCase = voteUseCase
        self.bind()
    }

    /// 살까말까 구독을 시작한다.
    private func bind() {
        self.observeSummaryUseCase.execute(id: self.id)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] summary in
                self?.receive(summary)
            }
            .store(in: &self.cancellables)
    }

    /// 받은 글을 반영한다. A/B 글을 처음 받으면 첫 상품을 고른다.
    private func receive(_ summary: ShouldIBuySummary) {
        if self.currentOption == nil, case let .choice(products) = summary.shouldIBuy.vote.kind {
            self.currentOption = products.first?.id
        }
        self.summary = summary
    }
}

// MARK: - 불러오기

extension ShouldIBuyPostViewModel {

    /// 글을 받아 오게 한다. 받은 글은 구독으로 온다.
    func reload() async {
        // TODO: 화면 상태와 에러 처리 PR에서 조회 실패를 처리한다.
        try? await self.loadSummaryUseCase.execute(id: self.id)
    }
}

// MARK: - 상품과 투표

extension ShouldIBuyPostViewModel {

    /// A/B 중 지금 보는 상품을 바꾼다. 투표와는 무관하다.
    func changeCurrentOption(_ option: Vote.Product.ID) {
        guard self.currentOption != nil else { return }

        self.currentOption = option
    }

    /// 투표 선택지를 고른다. 바뀐 글은 구독으로 받는다.
    func selectVoteOption(_ choice: Vote.Choice) async {
        guard let summary = self.summary else { return }

        // TODO: 화면 상태와 에러 처리 PR에서 투표 실패를 처리한다.
        try? await self.voteUseCase.execute(id: self.id, choice: choice, currentChoice: summary.myChoice)
    }
}

// MARK: - 표시 값

extension ShouldIBuyPostViewModel {

    /// 화면 위쪽 제목. A/B 투표는 "뭐살까", 단품이거나 글을 받기 전이면 "살까말까"다.
    var screenTitle: String {
        switch self.summary?.shouldIBuy.vote.kind {
        case .choice:
            "뭐살까"
        case .single, nil:
            "살까말까"
        }
    }

    /// 마감까지 남은 시간. 마감했거나 글을 받기 전이면 `nil`이다.
    var remainingTimeText: String? {
        guard let vote = self.summary?.shouldIBuy.vote, !vote.isClosed(at: Date()) else { return nil }

        return RemainingTimeFormat.text(until: vote.closesAt)
    }
}
