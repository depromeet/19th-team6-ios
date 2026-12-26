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

    /// 탭마다 보고 있는 살까말까 카드의 인덱스. 카드를 넘기거나 목록이 줄어 범위를 벗어나면 캐러셀이 바꾼다.
    var currentIndexes: [ShouldIBuyTab: Int] = [:]

    /// 지금 고른 탭. 그룹 글로 시작한다.
    private(set) var selectedTab = ShouldIBuyTab.group

    /// 투표 중인 살까말까 목록의 상태. 목록에는 그룹 글과 내 글이 함께 있고, 탭별로 나누는 일은 `ShouldIBuyTab`이 한다.
    private(set) var loadState: LoadState<[ShouldIBuySummary]> = .loading

    /// 이동할 화면. 이동하지 않았으면 `nil`이다.
    private(set) var destination: Destination?

    /// 살까말까 목록 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 처음 받아 오기를 시작했는지.
    @ObservationIgnored private var didStartLoading = false

    /// 투표 중인 살까말까 목록을 구독하는 UseCase.
    private let observeVotingSummaries: any ObserveVotingSummariesUseCase

    /// 투표 중인 살까말까 목록을 받아 오게 하는 UseCase.
    private let loadVotingSummaries: any LoadVotingSummariesUseCase

    /// 투표 버튼의 투표 정책(투표, 바꾸기, 취소)을 가진 UseCase.
    private let vote: any VoteUseCase

    /// 식별자로 상세 ViewModel을 만드는 클로저.
    private let makeShouldIBuyDetailViewModel: @MainActor (ShouldIBuy.ID) -> ShouldIBuyDetailViewModel

    /// UseCase와 상세 ViewModel을 만드는 클로저를 받아 만들고, 목록 구독을 시작한다.
    public init(
        observeVotingSummaries: any ObserveVotingSummariesUseCase,
        loadVotingSummaries: any LoadVotingSummariesUseCase,
        vote: any VoteUseCase,
        makeShouldIBuyDetailViewModel: @escaping @MainActor (ShouldIBuy.ID) -> ShouldIBuyDetailViewModel
    ) {
        self.observeVotingSummaries = observeVotingSummaries
        self.loadVotingSummaries = loadVotingSummaries
        self.vote = vote
        self.makeShouldIBuyDetailViewModel = makeShouldIBuyDetailViewModel
        self.bind()
    }

    /// 목록 구독을 시작한다.
    private func bind() {
        self.observeVotingSummaries.execute()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] summaries in
                self?.loadState.receive(summaries)
            }
            .store(in: &self.cancellables)
    }

    /// 처음이거나 에러 상태일 때만 목록을 받아 온다. 화면이 나타날 때마다 불러도 된다.
    /// 받는 중에 화면이 사라져도 취소하지 않는다. 탭을 옮긴 것이 조회 실패로 남지 않게 하기 위해서다.
    func loadIfNeeded() async {
        guard !self.didStartLoading || self.loadState.isFailed else { return }

        self.didStartLoading = true
        self.loadState.startLoading()
        await Task {
            await self.loadSummaries()
        }.value
    }

    /// 목록을 받아 온다. 받은 목록은 구독으로 오므로, 여기서는 실패만 상태에 반영한다.
    private func loadSummaries() async {
        do {
            try await self.loadVotingSummaries.execute()
        } catch {
            // TODO: 실패 안내 디자인이 정해지면, 보던 목록이 있을 때 토스트로 알린다. 지금은 화면이 그대로라 실패한 줄 모른다.
            self.loadState.fail()
        }
    }

    /// 그룹 글과 내 고민 중 보여 줄 탭을 고른다.
    func selectTab(_ tab: ShouldIBuyTab) {
        self.selectedTab = tab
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

    /// 투표 선택지(사 / 사지마, A / B)를 고른다.
    /// 투표인지 바꾸기인지 취소인지는 UseCase가 정한다. 판단 기준으로 목록 속 최신 내 투표를 넘긴다.
    /// 결과는 구독으로 받는다. 실패하면 보던 카드를 그대로 두고 콘솔에만 남긴다.
    func selectVoteOption(_ choice: Vote.Choice, id: ShouldIBuy.ID) async {
        guard let summary = self.summary(id: id) else { return }

        // TODO: 낙관적 업데이트가 필요하다. 지금은 서버 응답이 와야 득표 수가 바뀐다.
        do {
            try await self.vote.execute(id: id, choice: choice, currentChoice: summary.myChoice)
        } catch {
            // TODO: 실패 안내 디자인이 정해지면 투표 실패를 토스트로 알린다. 지금은 콘솔에만 남긴다.
            print("투표에 실패했다")
        }
    }

    /// 살까말까 글 작성을 시작한다. 작성 화면이 생기면 연결한다.
    func startWritingPost() {}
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

    /// 탭에 보여 줄 살까말까의 개수. 받은 목록이 없으면 `nil`이다.
    func summaryCount(in tab: ShouldIBuyTab) -> Int? {
        self.loadState.value?.count(where: tab.contains)
    }

    /// 식별자에 맞는 살까말까. 받은 목록이 없거나 목록에 없으면 `nil`이다.
    private func summary(id: ShouldIBuy.ID) -> ShouldIBuySummary? {
        self.loadState.value?.first { $0.shouldIBuy.id == id }
    }
}
