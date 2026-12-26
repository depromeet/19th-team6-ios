import Combine
import Foundation
import Observation

import FeatureUtils
import ShouldIBuyDomain

// MARK: - ShouldIBuyPostViewModel

/// 살까말까 상세 화면의 글 영역(글쓴이, 상품, 투표)의 상태와 동작을 담당한다. 글을 구독하고 불러오며, 내 글의 마감, 삭제도 한다.
/// 메뉴, 알럿, 툴바는 모른다. 그런 화면 전환은 상세 ViewModel이 맡는다.
@MainActor
@Observable
final class ShouldIBuyPostViewModel {

    /// 글의 상태. 값은 구독으로만 받고, 받은 글이 없는데 조회가 실패하면 에러가 된다. 홈에서 받아 둔 글이 있으면 조회를 기다리지 않고 로드됨이 된다.
    private(set) var loadState: LoadState<ShouldIBuySummary> = .loading

    /// A/B에서 지금 보는 상품. A/B가 아니거나 글을 받기 전이면 `nil`이다.
    private(set) var currentOption: Vote.Product.ID?

    /// 마지막 글 조회 작업. 조회한 적이 없으면 `nil`이다. 새 조회를 시작하면 취소해서 이전 조회의 실패를 버린다.
    @ObservationIgnored private var summaryTask: Task<Void, Never>?

    /// 살까말까 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 보여 줄 살까말까의 식별자.
    private let id: ShouldIBuy.ID

    /// 살까말까 하나를 구독하는 UseCase.
    private let observeSummary: any ObserveSummaryUseCase

    /// 살까말까 하나를 받아 오는 UseCase.
    private let loadSummary: any LoadSummaryUseCase

    /// 투표 버튼의 투표 정책(투표, 취소, 반대 투표)을 가진 UseCase.
    private let vote: any VoteUseCase

    /// 결정을 남기며 투표를 마감하는 UseCase.
    private let closeVote: any CloseVoteUseCase

    /// 살까말까를 지우는 UseCase.
    private let deleteShouldIBuy: any DeleteShouldIBuyUseCase

    /// 식별자와 UseCase를 받아 만들고, 살까말까 구독을 시작한다. 조회는 `reload()`가 시작한다.
    init(
        id: ShouldIBuy.ID,
        observeSummary: any ObserveSummaryUseCase,
        loadSummary: any LoadSummaryUseCase,
        vote: any VoteUseCase,
        closeVote: any CloseVoteUseCase,
        deleteShouldIBuy: any DeleteShouldIBuyUseCase
    ) {
        self.id = id
        self.observeSummary = observeSummary
        self.loadSummary = loadSummary
        self.vote = vote
        self.closeVote = closeVote
        self.deleteShouldIBuy = deleteShouldIBuy
        self.bind()
    }

    /// 살까말까 구독을 시작한다. 처음 글도, 그 뒤로 바뀐 글도 여기로 받는다.
    private func bind() {
        self.observeSummary.execute(id: self.id)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] summary in
                self?.receive(summary)
            }
            .store(in: &self.cancellables)
    }

    /// 받은 글을 반영한다. A/B 글을 처음 받으면 첫 상품을 고르고, 그 뒤로는 보던 상품을 그대로 둔다.
    private func receive(_ summary: ShouldIBuySummary) {
        if self.currentOption == nil, case let .choice(products) = summary.shouldIBuy.vote.kind {
            self.currentOption = products.first?.id
        }
        self.loadState.receive(summary)
    }
}

// MARK: - 불러오기

extension ShouldIBuyPostViewModel {

    /// 글을 불러온다. 진행 중인 조회가 있으면 취소하고 새로 시작한다. 처음에 언제 부를지는 상세 ViewModel이 정한다.
    /// 받은 글은 구독으로 온다. 실패하면 보던 글이 있을 때는 그대로 두고, 없으면 에러 상태로 바꾼다. 새 조회에 밀려 취소된 조회는 실패로 보지 않는다.
    func reload() async {
        self.summaryTask?.cancel()
        self.loadState.startLoading()
        let task = Task {
            await self.fetchSummary()
        }
        self.summaryTask = task
        await task.value
    }

    /// 글을 받아 오게 한다. 받은 글은 구독으로 온다. 새 조회에 밀려 취소됐으면 실패해도 상태를 바꾸지 않는다.
    private func fetchSummary() async {
        do {
            try await self.loadSummary.execute(id: self.id)
        } catch {
            guard !Task.isCancelled else { return }

            self.loadState.fail()
            // TODO: 실패 안내 디자인이 정해지면, 보던 글이 있을 때 토스트로 알린다. 지금은 콘솔에만 남긴다.
            print("살까말까 글을 불러오지 못했다")
        }
    }
}

// MARK: - 화면 정책

extension ShouldIBuyPostViewModel {

    /// 투표 선택지(사 / 사지마, A / B)를 고른다.
    /// 투표인지 취소인지 바꾸기인지는 UseCase가 정한다. 판단 기준으로 지금 보고 있는 내 투표를 넘긴다.
    /// 글을 받기 전이면 아무것도 하지 않는다. 실패하면 득표 수를 그대로 두고 콘솔에만 남긴다.
    func selectVoteOption(_ choice: Vote.Choice) async {
        guard let summary = self.loadState.value else { return }

        // TODO: 낙관적 업데이트가 필요하다. 지금은 서버 응답이 와야 득표 수가 바뀐다.
        do {
            try await self.vote.execute(id: self.id, choice: choice, currentChoice: summary.myChoice)
        } catch {
            // TODO: 실패 안내 디자인이 정해지면 투표 실패를 토스트로 알린다. 지금은 콘솔에만 남긴다.
            print("투표에 실패했다")
        }
    }

    /// 결정을 남기며 투표를 마감한다. 결과는 구독으로 받는다.
    func closeVote(with decision: Vote.Decision) async throws {
        try await self.closeVote.execute(id: self.id, decision: decision)
    }

    /// 살까말까를 지운다.
    func delete() async throws {
        try await self.deleteShouldIBuy.execute(id: self.id)
    }

    /// A/B 중 지금 보는 상품을 바꾼다. 투표와는 무관하다. 단품 투표에서는 아무것도 하지 않는다.
    func changeCurrentOption(_ option: Vote.Product.ID) {
        guard self.currentOption != nil else { return }

        self.currentOption = option
    }
}

// MARK: - 표시 값

extension ShouldIBuyPostViewModel {

    /// 화면 위쪽 제목. 단품은 "살까말까", A/B는 "뭐살까"다. 글을 받기 전이면 "살까말까"다.
    var screenTitle: String {
        switch self.loadState.value?.shouldIBuy.vote.kind {
        case .choice:
            "뭐살까"
        case .single, nil:
            "살까말까"
        }
    }

    /// 내 글을 관리(마감, 삭제)할 수 있는지. 내 글이고 투표가 끝나기 전일 때만 `true`다. 글을 받기 전이면 `false`다.
    func canManage(now: Date) -> Bool {
        guard let summary = self.loadState.value else { return false }

        return summary.isMine && !summary.shouldIBuy.vote.isClosed(at: now)
    }

    /// 마감까지 남은 시간. 마감했거나 글을 받기 전이면 `nil`이다.
    var remainingTimeText: String? {
        guard let vote = self.loadState.value?.shouldIBuy.vote, !vote.isClosed(at: Date()) else { return nil }

        return RemainingTimeFormat.text(until: vote.closesAt)
    }
}
