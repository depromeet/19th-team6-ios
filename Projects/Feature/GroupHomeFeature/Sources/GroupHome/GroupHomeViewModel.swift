import Combine
import Foundation
import Observation

import GroupDomain
import ShouldIBuyDomain
import ShouldIBuyFeature
import UserDomain

// MARK: - GroupHomeViewModel

/// 그룹 홈 화면의 상태와 사용자 액션을 담당한다.
@MainActor
@Observable
public final class GroupHomeViewModel {

    /// 현재 보고 있는 살까말까 카드의 인덱스. 카드를 넘기면 카드 스택이 바꾼다.
    var currentSummaryIndex = 0

    /// 상단에 나열할 그룹.
    private(set) var groups: [GroupSummary] = []

    /// 투표 중인 살까말까.
    private(set) var summaries: [ShouldIBuySummary] = []

    /// 불러온 작성자 프로필. 사용자 ID로 찾는다.
    private(set) var profiles: [UserProfile.ID: UserProfile] = [:]

    /// 이동 상태는 이 값 하나로만 나타낸다.
    private(set) var destination: Destination?

    /// 살까말까 목록 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 처음 불러오기를 시작했는지. `loadIfNeeded()`가 두 번 불러오지 않게 한다.
    @ObservationIgnored private var hasLoaded = false

    /// 내 그룹을 가져오는 UseCase.
    private let fetchMyGroups: any FetchMyGroupsUseCase

    /// 투표 중인 살까말까 목록을 구독하는 UseCase.
    private let observeVotingSummaries: any ObserveVotingSummariesUseCase

    /// 작성자 프로필을 가져오는 UseCase.
    private let fetchUserProfiles: any FetchUserProfilesUseCase

    /// 투표 버튼의 투표 정책(투표, 바꾸기, 취소)을 가진 UseCase.
    private let vote: any VoteUseCase

    /// 식별자로 상세 ViewModel을 만드는 클로저. 상세에 필요한 UseCase는 이 클로저를 만든 쪽이 안다.
    private let makeShouldIBuyDetailViewModel: @MainActor (ShouldIBuy.ID) -> ShouldIBuyDetailViewModel

    /// UseCase와 상세 ViewModel을 만드는 클로저를 받아 만들고, 목록 구독을 시작한다. `destination`을 넣으면 그 화면으로 이동한 채 시작한다.
    public init(
        fetchMyGroups: any FetchMyGroupsUseCase,
        observeVotingSummaries: any ObserveVotingSummariesUseCase,
        fetchUserProfiles: any FetchUserProfilesUseCase,
        vote: any VoteUseCase,
        makeShouldIBuyDetailViewModel: @escaping @MainActor (ShouldIBuy.ID) -> ShouldIBuyDetailViewModel,
        destination: Destination? = nil
    ) {
        self.fetchMyGroups = fetchMyGroups
        self.observeVotingSummaries = observeVotingSummaries
        self.fetchUserProfiles = fetchUserProfiles
        self.vote = vote
        self.makeShouldIBuyDetailViewModel = makeShouldIBuyDetailViewModel
        self.bindSummaries()
    }

    /// 목록 구독을 시작한다. 목록은 메인 스레드에서 받고, ViewModel이 사라지면 구독도 해제된다.
    private func bindSummaries() {
        self.observeVotingSummaries.execute()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] summaries in
                self?.summariesDidChange(summaries)
            }
            .store(in: &self.cancellables)
    }

    /// 아직 안 불러왔으면 그룹을 가져온다. 살까말까는 구독으로 받는다. 여러 번 불러도 처음 한 번만 불러온다.
    func loadIfNeeded() async {
        guard !self.hasLoaded else { return }
        self.hasLoaded = true

        // TODO: 서버 연동 시 살까말까 목록 요청 추가. 지금은 메모리 저장소라 구독만으로 받는다.

        // TODO: 서버 도입 후 그룹 조회 실패 처리하기 (공통 에러 처리 논의 필요). 지금은 실패해도 hasLoaded가 true라 다시 불러오지 않는다.
        guard let groups = try? await self.fetchMyGroups.execute() else { return }
        self.groups = groups
    }

    /// 구독으로 목록을 받았을 때. 보고 있던 것의 새 위치로 덱을 맞추고, 없어졌으면 첫 번째로 옮긴다.
    private func summariesDidChange(_ summaries: [ShouldIBuySummary]) {
        let viewingID = self.summary(at: self.currentSummaryIndex)?.shouldIBuy.id
        self.summaries = summaries
        self.currentSummaryIndex = summaries.firstIndex { $0.shouldIBuy.id == viewingID } ?? 0
    }

    /// 아직 없는 작성자 프로필을 가져온다.
    func loadProfiles() async {
        let ids = self.authorIDs.subtracting(self.profiles.keys)
        guard !ids.isEmpty else { return }

        // TODO: 서버 도입 후 실패 처리하기 (공통 에러 처리 논의 필요)
        guard let fetched = try? await self.fetchUserProfiles.execute(ids: ids) else { return }
        for profile in fetched {
            self.profiles[profile.id] = profile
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
        guard let summary = self.summaries.first(where: { $0.shouldIBuy.id == id }) else { return }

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

// MARK: - 표시 값

extension GroupHomeViewModel {

    /// 카드 덱의 인덱스 자리에 놓을 살까말까. 범위 밖이면 `nil`이라 덱이 거기서 멈춘다.
    func summary(at index: Int) -> ShouldIBuySummary? {
        self.summaries.indices.contains(index) ? self.summaries[index] : nil
    }

    /// 목록에 있는 작성자 ID.
    var authorIDs: Set<UserProfile.ID> {
        Set(self.summaries.map(\.shouldIBuy.authorID))
    }

    /// 공유한 그룹 중 내 그룹 목록에서 가장 앞선 그룹의 이름. 없으면 `nil`.
    func groupName(for groupIDs: Set<GroupSummary.ID>) -> String? {
        self.groups.first { groupIDs.contains($0.id) }?.name
    }
}
