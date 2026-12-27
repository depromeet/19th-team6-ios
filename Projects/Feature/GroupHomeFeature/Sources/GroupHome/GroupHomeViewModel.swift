import Combine
import Foundation
import Observation

import ShouldIBuyDomain
import ShouldIBuyFeature

// MARK: - GroupHomeViewModel

/// 그룹 홈 화면의 상태와 사용자 액션을 담당한다.
@MainActor
@Observable
public final class GroupHomeViewModel {

    /// 탭마다 보고 있는 살까말까 카드의 ID. 카드를 넘기거나 보던 글이 목록에서 빠지면 캐러셀이 바꾼다. 카드가 없는 탭은 키가 없다.
    var currentSummaryIDs: [ShouldIBuyTab: ShouldIBuy.ID] = [:]

    /// 지금 고른 탭. 그룹 글로 시작한다.
    private(set) var selectedTab = ShouldIBuyTab.group

    /// 투표 중인 살까말까. 그룹 글과 내 글이 함께 있고, 받아 오기 전이면 `nil`이다.
    private(set) var summaries: [ShouldIBuySummary]?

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

    /// 식별자로 상세 ViewModel을 만드는 클로저.
    private let makeShouldIBuyDetailViewModel: @MainActor (ShouldIBuy.ID) -> ShouldIBuyDetailViewModel

    /// UseCase와 상세 ViewModel을 만드는 클로저를 받아 만들고, 목록 구독을 시작한다.
    public init(
        observeVotingSummariesUseCase: any ObserveVotingSummariesUseCase,
        loadVotingSummariesUseCase: any LoadVotingSummariesUseCase,
        voteUseCase: any VoteUseCase,
        makeShouldIBuyDetailViewModel: @escaping @MainActor (ShouldIBuy.ID) -> ShouldIBuyDetailViewModel
    ) {
        self.observeVotingSummariesUseCase = observeVotingSummariesUseCase
        self.loadVotingSummariesUseCase = loadVotingSummariesUseCase
        self.voteUseCase = voteUseCase
        self.makeShouldIBuyDetailViewModel = makeShouldIBuyDetailViewModel
        self.bind()
    }

    /// 목록 구독을 시작한다.
    private func bind() {
        self.observeVotingSummariesUseCase.execute()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] summaries in
                self?.summaries = summaries
            }
            .store(in: &self.cancellables)
    }

    /// 처음 한 번만 목록을 받아 온다.
    func loadIfNeeded() async {
        guard !self.didStartLoading else { return }

        // TODO: 서버 도입 후 처음 받아 오는 도중 취소·실패하면 다시 불러오게 하기 (상태 enum 고려)
        self.didStartLoading = true
        await self.reload()
    }

    /// 목록을 다시 받아 오게 한다.
    func reload() async {
        // TODO: 서버 도입 후 목록 조회 실패 처리하기 (공통 에러 처리 논의 필요). 지금은 실패하면 기존 목록을 유지한다.
        try? await self.loadVotingSummariesUseCase.execute()
    }

    /// 그룹 글과 내 고민 중 보여 줄 탭을 고른다.
    func selectTab(_ tab: ShouldIBuyTab) {
        self.selectedTab = tab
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
        guard let summary = self.summary(id: id) else { return }

        // TODO: 서버 도입 후 투표 실패를 사용자에게 알리기 (공통 에러 처리 논의 필요). 지금은 실패하면 아무것도 바꾸지 않는다.
        try? await self.voteUseCase.execute(id: id, choice: choice, currentChoice: summary.myChoice)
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

    /// 탭에 보여 줄 살까말까의 개수. 받아 오기 전이면 `nil`이다.
    func summaryCount(in tab: ShouldIBuyTab) -> Int? {
        self.summaries?.count(where: tab.contains)
    }

    /// 식별자에 맞는 살까말까. 받아 오기 전이거나 목록에 없으면 `nil`이다.
    private func summary(id: ShouldIBuy.ID) -> ShouldIBuySummary? {
        self.summaries?.first { $0.shouldIBuy.id == id }
    }
}
