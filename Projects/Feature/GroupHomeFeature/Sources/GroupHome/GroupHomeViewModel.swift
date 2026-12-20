import Combine
import Foundation
import Observation

import ShouldIBuyDomain
import ShouldIBuyFeature
import UserDomain

// MARK: - GroupHomeViewModel

/// 그룹 홈 화면의 상태와 사용자 액션을 담당한다.
@MainActor
@Observable
public final class GroupHomeViewModel {

    /// 현재 보고 있는 살까말까 카드의 인덱스. 카드를 넘기거나 목록이 줄어 범위를 벗어나면 캐러셀이 바꾼다.
    var currentSummaryIndex = 0

    /// 투표 중인 살까말까. 받아 오기 전이면 `nil`이다.
    private(set) var summaries: [ShouldIBuySummary]?

    /// 불러온 작성자 프로필. 사용자 ID로 찾는다.
    private(set) var profiles: [UserProfile.ID: UserProfile] = [:]

    /// 이동 상태는 이 값 하나로만 나타낸다.
    private(set) var destination: Destination?

    /// 살까말까 목록 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 처음 받아 오기를 시작했는지.
    @ObservationIgnored private var didStartLoading = false

    /// 투표 중인 살까말까 목록을 구독하는 UseCase.
    private let observeVotingSummaries: any ObserveVotingSummariesUseCase

    /// 투표 중인 살까말까 목록을 받아 오게 하는 UseCase.
    private let loadVotingSummaries: any LoadVotingSummariesUseCase

    /// 작성자 프로필을 가져오는 UseCase.
    private let fetchUserProfiles: any FetchUserProfilesUseCase

    /// 투표 버튼의 투표 정책(투표, 바꾸기, 취소)을 가진 UseCase.
    private let vote: any VoteUseCase

    /// 식별자로 상세 ViewModel을 만드는 클로저. 상세에 필요한 UseCase는 이 클로저를 만든 쪽이 안다.
    private let makeShouldIBuyDetailViewModel: @MainActor (ShouldIBuy.ID) -> ShouldIBuyDetailViewModel

    /// UseCase와 상세 ViewModel을 만드는 클로저를 받아 만들고, 목록 구독을 시작한다.
    public init(
        observeVotingSummaries: any ObserveVotingSummariesUseCase,
        loadVotingSummaries: any LoadVotingSummariesUseCase,
        fetchUserProfiles: any FetchUserProfilesUseCase,
        vote: any VoteUseCase,
        makeShouldIBuyDetailViewModel: @escaping @MainActor (ShouldIBuy.ID) -> ShouldIBuyDetailViewModel
    ) {
        self.observeVotingSummaries = observeVotingSummaries
        self.loadVotingSummaries = loadVotingSummaries
        self.fetchUserProfiles = fetchUserProfiles
        self.vote = vote
        self.makeShouldIBuyDetailViewModel = makeShouldIBuyDetailViewModel
        self.bind()
    }

    /// 목록 구독을 시작한다.
    private func bind() {
        self.observeVotingSummaries.execute()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] summaries in
                self?.summariesDidChange(summaries)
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
        try? await self.loadVotingSummaries.execute()
    }

    /// 구독으로 목록을 받았을 때. 목록을 바꾸고, 아직 없는 작성자 프로필을 받는다.
    private func summariesDidChange(_ summaries: [ShouldIBuySummary]) {
        self.summaries = summaries
        self.loadAuthorProfiles(in: summaries)
    }

    /// 목록의 작성자 중 아직 없는 프로필을 받는다.
    private func loadAuthorProfiles(in summaries: [ShouldIBuySummary]) {
        let ids = self.authorIDsWithoutProfile(in: summaries)
        guard !ids.isEmpty else { return }

        Task {
            // TODO: 서버 도입 후 프로필 조회 실패 처리하기 (공통 에러 처리 논의 필요)
            guard let fetchedProfiles = try? await self.fetchUserProfiles.execute(ids: ids) else { return }

            for profile in fetchedProfiles {
                self.profiles[profile.id] = profile
            }
        }
    }

    /// 식별자로 상세 ViewModel을 만들어 상세로 이동한다.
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
    /// 결과는 구독으로 받고, 실패하면 아무것도 바꾸지 않는다.
    func selectVoteOption(_ choice: Vote.Choice, id: ShouldIBuy.ID) async {
        guard let summary = self.summary(id: id) else { return }

        // TODO: 서버 도입 후 투표 실패를 사용자에게 알리기 (공통 에러 처리 논의 필요). 지금은 실패하면 아무것도 바꾸지 않는다.
        try? await self.vote.execute(id: id, choice: choice, currentChoice: summary.myChoice)
    }

    /// 살까말까 글 작성을 시작한다. 작성 화면이 생기면 연결한다.
    func startWritingPost() {}
}

// MARK: - 이동 대상

extension GroupHomeViewModel {

    /// 그룹 홈에서 push할 수 있는 화면. 이동 상태는 `destination` 하나로만 나타내고, 화면이 늘면 case를 더한다.
    /// 이동 대상이 그 화면의 ViewModel을 들고 있다. 같은 ViewModel 인스턴스끼리만 같은 대상으로 본다.
    public enum Destination: Hashable {

        /// 살까말까 상세와 그 ViewModel.
        case shouldIBuyDetail(ShouldIBuyDetailViewModel)

        /// 같은 case이고 ViewModel 인스턴스가 같으면 같은 대상이다.
        public static func == (lhs: Destination, rhs: Destination) -> Bool {
            switch (lhs, rhs) {
            case let (.shouldIBuyDetail(lhsViewModel), .shouldIBuyDetail(rhsViewModel)):
                lhsViewModel === rhsViewModel
            }
        }

        /// ViewModel 인스턴스를 기준으로 해시한다.
        public func hash(into hasher: inout Hasher) {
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
        self.summaries?.first { $0.shouldIBuy.id == id }
    }

    /// 목록의 작성자 중 프로필을 아직 받지 않은 사람의 ID.
    private func authorIDsWithoutProfile(in summaries: [ShouldIBuySummary]) -> Set<UserProfile.ID> {
        Set(summaries.map(\.shouldIBuy.authorID)).subtracting(self.profiles.keys)
    }
}
