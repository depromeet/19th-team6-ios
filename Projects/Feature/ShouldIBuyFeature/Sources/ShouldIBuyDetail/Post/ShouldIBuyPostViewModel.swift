import Combine
import Foundation
import Observation

import FeatureUtils
import ShouldIBuyDomain

// MARK: - ShouldIBuyPostViewModel

/// 살까말까 상세의 글 영역 ViewModel. 투표와 내 글의 마감, 삭제도 맡는다.
@MainActor
@Observable
final class ShouldIBuyPostViewModel {

    /// 글의 상태. 값은 구독으로만 받고, 홈에서 받아 둔 글이 있으면 조회 전에도 로드됨이 된다.
    private(set) var loadState: LoadState<ShouldIBuySummary> = .loading

    /// A/B에서 지금 보는 상품. A/B가 아니거나 글을 받기 전이면 `nil`이다.
    private(set) var currentOption: Vote.Product.ID?

    /// 투표가 실패했을 때 할 일. 상세 ViewModel이 넣는다.
    @ObservationIgnored var onVoteFailure: (() -> Void)?

    /// 마지막 글 조회 작업. 조회한 적이 없으면 `nil`이다.
    @ObservationIgnored private var summaryTask: Task<ReloadResult, Never>?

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

    /// 결정을 남기며 투표를 마감하는 UseCase.
    private let closeVoteUseCase: any CloseVoteUseCase

    /// 살까말까를 지우는 UseCase.
    private let deleteShouldIBuyUseCase: any DeleteShouldIBuyUseCase

    /// 식별자와 UseCase를 받아 만들고, 살까말까 구독을 시작한다.
    init(
        id: ShouldIBuy.ID,
        observeSummaryUseCase: any ObserveSummaryUseCase,
        loadSummaryUseCase: any LoadSummaryUseCase,
        voteUseCase: any VoteUseCase,
        closeVoteUseCase: any CloseVoteUseCase,
        deleteShouldIBuyUseCase: any DeleteShouldIBuyUseCase
    ) {
        self.id = id
        self.observeSummaryUseCase = observeSummaryUseCase
        self.loadSummaryUseCase = loadSummaryUseCase
        self.voteUseCase = voteUseCase
        self.closeVoteUseCase = closeVoteUseCase
        self.deleteShouldIBuyUseCase = deleteShouldIBuyUseCase
        self.bind()
    }
}

// MARK: - 불러오기

extension ShouldIBuyPostViewModel {

    /// 글을 불러온다. 진행 중인 조회는 취소한다.
    @discardableResult
    func reload() async -> ReloadResult {
        self.summaryTask?.cancel()
        self.loadState.startLoading()
        let task = Task {
            await self.fetchSummary()
        }
        self.summaryTask = task
        return await task.value
    }

    /// 글을 받아 온다. 받은 글은 구독으로 오므로 실패만 상태에 반영하고, 취소된 조회의 실패는 버린다.
    private func fetchSummary() async -> ReloadResult {
        do {
            try await self.loadSummaryUseCase.execute(id: self.id)
            return .finished
        } catch {
            guard !Task.isCancelled else {
                return .finished
            }

            self.loadState.fail()
            return self.loadState.isFailed ? .finished : .failedKeepingContent
        }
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

        self.loadState.receive(summary)
    }
}

// MARK: - 상품과 투표

extension ShouldIBuyPostViewModel {

    /// A/B 중 지금 보는 상품을 바꾼다. 투표와는 무관하다.
    func changeCurrentOption(_ option: Vote.Product.ID) {
        guard self.currentOption != nil else {
            return
        }

        self.currentOption = option
    }

    /// 투표 선택지를 고른다. 바뀐 글은 구독으로 먼저 오고, 실패하면 누르기 전 글이 다시 온다.
    func selectVoteOption(_ choice: Vote.Choice) async {
        guard let summary = self.loadState.value else {
            return
        }

        do {
            try await self.voteUseCase.execute(id: self.id, choice: choice, currentChoice: summary.myChoice)
        } catch {
            self.onVoteFailure?()
        }
    }
}

// MARK: - 내 글 관리

extension ShouldIBuyPostViewModel {

    /// 내 글을 마감하거나 지울 수 있는지. 내 글이고 투표가 끝나기 전일 때만 `true`다.
    func canManage(now: Date) -> Bool {
        guard let summary = self.loadState.value else {
            return false
        }

        return summary.isMine && !summary.shouldIBuy.vote.isClosed(at: now)
    }

    /// 결정을 남기며 투표를 마감한다.
    func closeVote(with decision: Vote.Decision) async throws {
        try await self.closeVoteUseCase.execute(id: self.id, decision: decision)
    }

    /// 살까말까를 지운다.
    func delete() async throws {
        try await self.deleteShouldIBuyUseCase.execute(id: self.id)
    }
}

// MARK: - 표시 값

extension ShouldIBuyPostViewModel {

    /// 화면 위쪽 제목. A/B 투표는 "뭐살까", 단품이거나 글을 받기 전이면 "살까말까"다.
    var screenTitle: String {
        switch self.loadState.value?.shouldIBuy.vote.kind {
        case .choice:
            "뭐살까"
        case .single, nil:
            "살까말까"
        }
    }

    /// 투표 마감까지 남은 시간. 마감했으면 `nil`이다.
    func remainingTimeText(of vote: Vote) -> String? {
        guard !vote.isClosed(at: Date()) else {
            return nil
        }

        return RemainingTimeFormat.text(until: vote.closesAt)
    }
}
