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

    /// 투표 중인 살까말까 목록의 상태.
    private(set) var loadState: LoadState<[ShouldIBuySummary]> = .loading

    /// 지금 고른 탭.
    private(set) var selectedTab = ShouldIBuyTab.group

    /// 탭마다 보고 있는 카드의 글 식별자. 아직 넘겨 보지 않은 탭은 값이 없다.
    var currentSummaryIDs: [ShouldIBuyTab: ShouldIBuy.ID] = [:]

    /// 이동할 화면. 이동하지 않았으면 `nil`이다.
    private(set) var destination: Destination?

    /// 마지막으로 띄운 에러 토스트. 새 값이 들어올 때마다 화면이 토스트를 띄운다.
    private(set) var failureToast: FailureToast?

    /// 처음 받아 오기를 시작했는지.
    @ObservationIgnored private var didStartLoading = false

    /// 진행 중인 목록 조회 작업. 조회하고 있지 않으면 `nil`이다.
    @ObservationIgnored private var loadTask: Task<Void, Never>?

    /// 살까말까 목록 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 투표 중인 살까말까 목록을 구독하는 UseCase.
    private let observeVotingSummariesUseCase: any ObserveVotingSummariesUseCase

    /// 투표 중인 살까말까 목록을 받아 오게 하는 UseCase.
    private let loadVotingSummariesUseCase: any LoadVotingSummariesUseCase

    /// 투표 버튼의 투표 정책(투표, 바꾸기, 취소)을 가진 UseCase.
    private let voteUseCase: any VoteUseCase

    /// 채팅방 만들기 ViewModel을 만드는 클로저.
    let makeCreateChatViewModel: @MainActor () -> CreateChatViewModel

    /// 채팅방 들어가기 ViewModel을 만드는 클로저.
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
}

// MARK: - 불러오기

extension GroupHomeViewModel {

    /// 처음 진입하거나 이전 조회가 실패했을 때 다시 요청한다.
    func loadIfNeeded() async {
        guard !self.didStartLoading || self.loadState.isFailed else {
            return
        }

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
                // 보던 목록이 남아 있으면 실패 화면이 없으니 따로 알린다.
                if !self.loadState.isFailed {
                    self.failureToast = FailureToast(.temporary)
                }
            }
        }
        self.loadTask = task
        await task.value
    }

    /// 목록 구독을 시작한다.
    private func bind() {
        self.observeVotingSummariesUseCase.execute()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] summaries in
                guard let self else {
                    return
                }

                self.loadState.receive(summaries)
            }
            .store(in: &self.cancellables)
    }
}

// MARK: - 탭

extension GroupHomeViewModel {

    /// 탭을 고른다.
    func selectTab(_ tab: ShouldIBuyTab) {
        self.selectedTab = tab
    }

    /// 탭에 든 글 수. 목록을 받아 오기 전이면 `nil`이다.
    func summaryCount(in tab: ShouldIBuyTab) -> Int? {
        self.loadState.value?.count(where: tab.contains)
    }
}

// MARK: - 투표

extension GroupHomeViewModel {

    /// 투표 선택지(사 / 사지마, A / B)를 고른다.
    /// 투표인지 바꾸기인지 취소인지는 UseCase가 정한다. 판단 기준으로 목록 속 최신 내 투표를 넘긴다.
    /// 바뀐 카드는 구독으로 먼저 오고, 실패하면 누르기 전 카드가 다시 오고 에러 토스트로 알린다.
    func selectVoteOption(_ choice: Vote.Choice, id: ShouldIBuy.ID) async {
        guard let summary = self.summary(id: id), !summary.isMine else {
            return
        }

        do {
            try await self.voteUseCase.execute(id: id, choice: choice, currentChoice: summary.myChoice)
        } catch {
            self.failureToast = FailureToast(.vote)
        }
    }

    /// 식별자에 맞는 살까말까. 받아 오기 전이거나 목록에 없으면 `nil`이다.
    private func summary(id: ShouldIBuy.ID) -> ShouldIBuySummary? {
        self.loadState.value?.first { $0.shouldIBuy.id == id }
    }
}

// MARK: - 화면 전환

extension GroupHomeViewModel {

    /// 다른 화면으로 이동해 있는지. 앱이 홈 위에 띄운 버튼을 감출 때 쓴다.
    public var isShowingDestination: Bool {
        self.destination != nil
    }

    /// 살까말까 상세로 이동한다.
    func showShouldIBuyDetail(id: ShouldIBuy.ID) {
        self.show(.shouldIBuyDetail(self.makeShouldIBuyDetailViewModel(id)))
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
