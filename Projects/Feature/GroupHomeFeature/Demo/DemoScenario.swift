import Foundation

import GroupDataProvider
import GroupDomain
import GroupHomeFeature
import ShouldIBuyDataProvider
import ShouldIBuyDomain
import ShouldIBuyFeature
import UserDataProvider
import UserDomain

// MARK: - DemoScenario

/// 데모 목록에서 고를 수 있는 살까말까 데이터 구성.
enum DemoScenario: CaseIterable, Hashable {

    /// 여덟 개. page control의 5칸 모양을 확인한다.
    case eight

    /// 여러 개.
    case many

    /// 한 개.
    case single

    /// 없음.
    case empty

    /// 구성에 해당하는 살까말까.
    var summaries: [ShouldIBuySummary] {
        switch self {
        case .eight:
            InMemoryShouldIBuyRepository.sampleSummaries
        case .many:
            Array(InMemoryShouldIBuyRepository.sampleSummaries.prefix(3))
        case .single:
            Array(InMemoryShouldIBuyRepository.sampleSummaries.prefix(1))
        case .empty:
            []
        }
    }

    /// 목록과 내비게이션 바에 보이는 이름.
    var title: String {
        switch self {
        case .eight, .many, .single:
            "카드 \(self.summaries.count.formatted())개"
        case .empty:
            "카드 없음"
        }
    }

    /// 이 구성의 더미 데이터로 그룹 홈 ViewModel을 만든다.
    /// 홈과 상세의 UseCase는 같은 메모리 저장소를 쓴다. 상세 ViewModel을 만드는 클로저도 여기서 만들어 넘긴다.
    @MainActor
    func makeViewModel() -> GroupHomeViewModel {
        let groupRepository = InMemoryGroupRepository()
        let shouldIBuyRepository = InMemoryShouldIBuyRepository(summaries: self.summaries)
        let profileRepository = InMemoryUserProfileRepository()
        let commentRepository = InMemoryShouldIBuyCommentRepository(summaryRepository: shouldIBuyRepository)

        let makeShouldIBuyDetailViewModel: @MainActor (ShouldIBuy.ID) -> ShouldIBuyDetailViewModel = { id in
            ShouldIBuyDetailViewModel(
                id: id,
                observeSummary: ObserveSummaryUseCaseImpl(repository: shouldIBuyRepository),
                refreshSummary: RefreshSummaryUseCaseImpl(repository: shouldIBuyRepository),
                vote: VoteUseCaseImpl(repository: shouldIBuyRepository),
                fetchUserProfile: FetchUserProfileUseCaseImpl(repository: profileRepository),
                fetchUserProfiles: FetchUserProfilesUseCaseImpl(repository: profileRepository),
                fetchCommonGroups: FetchCommonGroupsUseCaseImpl(repository: groupRepository),
                fetchComments: FetchCommentsUseCaseImpl(repository: commentRepository),
                postComment: PostCommentUseCaseImpl(
                    commentRepository: commentRepository,
                    shouldIBuyRepository: shouldIBuyRepository
                )
            )
        }

        return GroupHomeViewModel(
            observeVotingSummaries: ObserveVotingSummariesUseCaseImpl(repository: shouldIBuyRepository),
            loadVotingSummaries: LoadVotingSummariesUseCaseImpl(repository: shouldIBuyRepository),
            fetchUserProfiles: FetchUserProfilesUseCaseImpl(repository: profileRepository),
            vote: VoteUseCaseImpl(repository: shouldIBuyRepository),
            makeShouldIBuyDetailViewModel: makeShouldIBuyDetailViewModel
        )
    }
}

// MARK: - Identifiable

extension DemoScenario: Identifiable {

    /// 목록 식별자.
    var id: Self {
        self
    }
}
