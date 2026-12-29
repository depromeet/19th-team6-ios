import Combine
import Foundation
import Observation

import FeatureUtils
import ShouldIBuyDomain
import ShouldIBuyFeature

// MARK: - GroupHomeViewModel

/// 그룹 홈 화면의 상태와 사용자 액션을 담당한다.
@MainActor
@Observable
public final class GroupHomeViewModel {

    /// 현재 보고 있는 살까말까 카드의 인덱스. 카드를 넘기거나 목록이 줄어 범위를 벗어나면 캐러셀이 바꾼다.
    var currentSummaryIndex = 0

    /// 투표 중인 살까말까. 받아 오기 전이면 `nil`이다.
    private(set) var loadState: LoadState<[ShouldIBuySummary]> = .loading
    private(set) var errorMessage: String?
    @ObservationIgnored private var loadTask: Task<Void, Never>?
    private(set) var selectedTab = ShouldIBuyTab.group

    var summaries: [ShouldIBuySummary]? {
        self.loadState.value?.filter(self.selectedTab.contains)
    }

    func summaryCount(in tab: ShouldIBuyTab) -> Int? {
        self.loadState.value?.count(where: tab.contains)
    }

    func selectTab(_ tab: ShouldIBuyTab) {
        self.currentSummaryIndex = 0
        self.selectedTab = tab
    }

    /// 이동할 화면. 이동하지 않았으면 `nil`이다.
    private(set) var destination: Destination?

    /// 살까말까 목록 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 처음 받아 오기를 시작했는지.
    @ObservationIgnored private var didStartLoading = false

    /// 투표 중인 살까말까 목록을 구독하는 UseCase.
    private let observeVotingSummariesUseCase: any ObserveVotingSummariesUseCase

    /// 투표 중인 살까말까 목록을 받아 오게 하는 UseCase.
    private let loadVotingSummariesUseCase: any LoadVotingSummariesUseCase

    /// 투표 버튼의 투표 정책(투표, 바꾸기, 취소)을 가진 UseCase.
    private let voteUseCase: any VoteUseCase

    let makeCreateChatViewModel: @MainActor () -> CreateChatViewModel
    let makeJoinChatViewModel: @MainActor () -> JoinChatViewModel

    /// 식별자로 상세 ViewModel을 만드는 클로저.
    private let makeShouldIBuyDetailViewModel: @MainActor (ShouldIBuy.ID) -> ShouldIBuyDetailViewModel

    /// UseCase와 상세 ViewModel을 만드는 클로저를 받아 만들고, 목록 구독을 시작한다.
    public init(
        observeVotingSummariesUseCase: any ObserveVotingSummariesUseCase,
        loadVotingSummariesUseCase: any LoadVotingSummariesUseCase,
        voteUseCase: any VoteUseCase,
        makeCreateChatViewModel: @escaping @MainActor () -> CreateChatViewModel,
        makeJoinChatViewModel: @escaping @MainActor () -> JoinChatViewModel,
        makeShouldIBuyDetailViewModel: @escaping @MainActor (ShouldIBuy.ID) -> ShouldIBuyDetailViewModel
    ) {
        self.observeVotingSummariesUseCase = observeVotingSummariesUseCase
        self.loadVotingSummariesUseCase = loadVotingSummariesUseCase
        self.voteUseCase = voteUseCase
        self.makeCreateChatViewModel = makeCreateChatViewModel
        self.makeJoinChatViewModel = makeJoinChatViewModel
        self.makeShouldIBuyDetailViewModel = makeShouldIBuyDetailViewModel
        self.bind()
    }

    /// 목록 구독을 시작한다.
    private func bind() {
        self.observeVotingSummariesUseCase.execute()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] summaries in
                guard let self else { return }
                if self.summaries?.first?.shouldIBuy.id != summaries.first(where: self.selectedTab.contains)?.shouldIBuy
                    .id {
                    self.currentSummaryIndex = 0
                }
                self.loadState.receive(summaries)
            }
            .store(in: &self.cancellables)
    }

    /// 처음 진입하거나 이전 조회가 실패했을 때 다시 요청한다.
    func loadIfNeeded() async {
        guard !self.didStartLoading || self.loadState.isFailed else { return }
        await self.reload()
    }

    /// 입장 전에 시작한 조회가 끝난 뒤 새 그룹까지 다시 받는다.
    func reloadAfterJoining() async {
        await self.loadTask?.value
        await self.reload()
    }

    /// 응답은 Combine 구독으로 받는다. 새로고침 실패 시 기존 목록은 유지한다.
    func reload() async {
        if let loadTask {
            await loadTask.value
            return
        }

        self.didStartLoading = true
        self.loadState.startLoading()
        let task = Task {
            defer { self.loadTask = nil }
            do {
                try await self.loadVotingSummariesUseCase.execute()
            } catch {
                self.loadState.fail()
                if self.loadState.value != nil {
                    self.errorMessage = "목록을 새로고침하지 못했어요."
                }
            }
        }
        self.loadTask = task
        await task.value
    }

    func dismissError() {
        self.errorMessage = nil
    }

    /// 살까말까 상세로 이동한다.
    func showShouldIBuyDetail(id: ShouldIBuy.ID) {
        self.show(.shouldIBuyDetail(self.makeShouldIBuyDetailViewModel(id)))
    }

    /// 다른 화면으로 이동해 있는지. 앱이 홈 위에 띄운 버튼을 감출 때 쓴다.
    public var isShowingDestination: Bool {
        self.destination != nil
    }

    /// 이동한 화면을 닫는다.
    func closeDestination() {
        self.destination = nil
    }

    /// 이동 대상의 닫기 동작을 연결하고 이동한다.
    private func show(_ destination: Destination) {
        switch destination {
        case let .shouldIBuyDetail(viewModel):
            viewModel.onClose = { [weak self] in
                self?.closeDestination()
            }
        }
        self.destination = destination
    }

    /// 투표 선택지(사 / 사지마, A / B)를 고른다.
    /// 투표인지 바꾸기인지 취소인지는 UseCase가 정한다. 판단 기준으로 목록 속 최신 내 투표를 넘긴다.
    /// 결과는 구독으로 받고, 실패하면 아무것도 바꾸지 않는다.
    func selectVoteOption(_ choice: Vote.Choice, id: ShouldIBuy.ID) async {
        guard let summary = self.summary(id: id), !summary.isMine else { return }

        do {
            try await self.voteUseCase.execute(id: id, choice: choice, currentChoice: summary.myChoice)
        } catch {
            self.errorMessage = "투표하지 못했어요. 다시 시도해주세요."
        }
    }
}

// MARK: - GroupHomeViewModel.Destination

extension GroupHomeViewModel {

    /// 그룹 홈에서 push할 수 있는 화면. 이동 상태는 `destination` 하나로만 나타내고, 화면이 늘면 case를 더한다.
    enum Destination: Hashable {

        /// 살까말까 상세와 그 ViewModel.
        case shouldIBuyDetail(ShouldIBuyDetailViewModel)

        /// 같은 case이고 ViewModel 인스턴스가 같으면 같은 대상이다.
        static func == (lhs: Destination, rhs: Destination) -> Bool {
            switch (lhs, rhs) {
            case let (.shouldIBuyDetail(lhsViewModel), .shouldIBuyDetail(rhsViewModel)):
                lhsViewModel === rhsViewModel
            }
        }

        /// ViewModel 인스턴스를 기준으로 해시한다.
        func hash(into hasher: inout Hasher) {
            switch self {
            case let .shouldIBuyDetail(viewModel):
                hasher.combine(ObjectIdentifier(viewModel))
            }
        }
    }
}

// MARK: - 목록에서 찾기

extension GroupHomeViewModel {

    /// 식별자에 맞는 살까말까. 받아 오기 전이거나 목록에 없으면 `nil`이다.
    private func summary(id: ShouldIBuy.ID) -> ShouldIBuySummary? {
        self.loadState.value?.first { $0.shouldIBuy.id == id }
    }
}
