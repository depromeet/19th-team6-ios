import Combine
import Foundation
import Observation

import ShouldIBuyDomain
import UserDomain

// MARK: - GroupHomeViewModel

/// 그룹 홈 화면의 상태와 사용자 액션을 담당한다.
@MainActor
@Observable
public final class GroupHomeViewModel {

    /// 현재 보고 있는 살까말까 카드의 인덱스. 카드를 넘기면 카드 스택이 바꾼다.
    var currentSummaryIndex = 0

    /// 투표 중인 살까말까.
    private(set) var summaries: [ShouldIBuySummary] = []

    /// 불러온 작성자 프로필. 사용자 ID로 찾는다.
    private(set) var profiles: [UserProfile.ID: UserProfile] = [:]

    /// 살까말까 목록 구독. ViewModel이 사라지면 함께 해제된다.
    @ObservationIgnored private var cancellables: Set<AnyCancellable> = []

    /// 진행 중인 프로필 조회. 새 목록이 오면 취소하고 다시 시작한다.
    @ObservationIgnored private var profilesTask: Task<Void, Never>?

    /// 투표 중인 살까말까 목록을 구독하는 UseCase.
    private let observeVotingSummaries: any ObserveVotingSummariesUseCase

    /// 작성자 프로필을 가져오는 UseCase.
    private let fetchUserProfiles: any FetchUserProfilesUseCase

    /// 투표 버튼의 투표 정책(투표, 바꾸기, 취소)을 가진 UseCase.
    private let vote: any VoteUseCase

    /// UseCase를 받아 만들고, 목록 구독을 시작한다.
    public init(
        observeVotingSummaries: any ObserveVotingSummariesUseCase,
        fetchUserProfiles: any FetchUserProfilesUseCase,
        vote: any VoteUseCase
    ) {
        self.observeVotingSummaries = observeVotingSummaries
        self.fetchUserProfiles = fetchUserProfiles
        self.vote = vote
        self.bind()
    }

    /// 목록 구독을 시작한다. 목록은 메인 스레드에서 받고, ViewModel이 사라지면 구독도 해제된다.
    private func bind() {
        self.observeVotingSummaries.execute()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] summaries in
                self?.summariesDidChange(summaries)
            }
            .store(in: &self.cancellables)
    }

    /// 구독으로 목록을 받았을 때. 목록을 바꾸고, 아직 없는 작성자 프로필을 받는다.
    private func summariesDidChange(_ summaries: [ShouldIBuySummary]) {
        self.summaries = summaries
        self.loadAuthorProfiles()
    }

    /// 목록의 작성자 중 아직 없는 프로필을 받는다. 앞선 조회가 진행 중이면 취소하고 새로 받는다.
    /// 투표로 목록이 다시 와도 작성자가 같으면 요청하지 않는다.
    private func loadAuthorProfiles() {
        let ids = Set(self.summaries.map(\.shouldIBuy.authorID)).subtracting(self.profiles.keys)
        guard !ids.isEmpty else { return }

        self.profilesTask?.cancel()
        
        self.profilesTask = Task {
            // TODO: 서버 도입 후 프로필 조회 실패 처리하기 (공통 에러 처리 논의 필요)
            guard let fetchedProfiles = try? await self.fetchUserProfiles.execute(ids: ids) else { return }
            guard !Task.isCancelled else { return }

            for profile in fetchedProfiles {
                self.profiles[profile.id] = profile
            }
        }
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

// MARK: - 표시 값

extension GroupHomeViewModel {

    /// 카드 덱의 인덱스 자리에 놓을 살까말까. 범위 밖이면 `nil`이라 덱이 거기서 멈춘다.
    func summary(at index: Int) -> ShouldIBuySummary? {
        self.summaries.indices.contains(index) ? self.summaries[index] : nil
    }
}
