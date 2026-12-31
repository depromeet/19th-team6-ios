import Foundation

import GroupDataProvider
import GroupDomain
import GroupHomeFeature
import ShouldIBuyDataProvider
import ShouldIBuyDomain
import ShouldIBuyFeature

// MARK: - DemoScenario

/// 데모 목록에서 고를 수 있는 살까말까 데이터 구성.
enum DemoScenario: CaseIterable, Hashable {

    /// 그룹 7개, 내 고민 2개. page control의 5칸 모양을 확인한다.
    case seven

    /// 그룹 3개, 내 고민 1개.
    case three

    /// 그룹 1개, 내 고민 1개. 점이 하나인 모양을 확인한다.
    case single

    /// 둘 다 없음.
    case empty

    /// 목록 불러오기가 끝나지 않음. 로딩 화면을 확인한다.
    case loading

    /// 그룹 3개, 내 고민 1개이고 투표가 늘 실패함. 에러 토스트를 확인한다.
    case voteFailure

    /// 구성에 해당하는 살까말까. 그룹 글 다음에 내 고민을 둔다.
    var summaries: [ShouldIBuySummary] {
        let samples = MockShouldIBuyDataSource.sampleSummaries
        let group = samples.filter { !$0.isMine }
        let mine = samples.filter(\.isMine)
        return switch self {
        case .seven: group + mine
        case .three, .voteFailure: Array(group.prefix(3) + mine.suffix(1))
        case .single: Array(group.prefix(1) + mine.prefix(1))
        case .empty, .loading: []
        }
    }

    /// 목록과 내비게이션 바에 보이는 이름.
    var title: String {
        let mineCount = self.summaries.count(where: \.isMine)
        return switch self {
        case .empty: "카드 없음"
        case .loading: "로딩 중"
        case .voteFailure: "그룹 홈 · 투표"
        case .seven, .three, .single: "그룹 \(self.summaries.count - mineCount)개 · 내 고민 \(mineCount)개"
        }
    }

    /// 이 구성의 더미 데이터로 그룹 홈 ViewModel을 만든다.
    @MainActor
    func makeViewModel() -> GroupHomeViewModel {
        let shouldIBuyDataSource = MockShouldIBuyDataSource(summaries: self.summaries)
        let shouldIBuyRepository = PublishingShouldIBuyRepository(dataSource: shouldIBuyDataSource)
        let commentRepository = InMemoryShouldIBuyCommentRepository(shouldIBuyDataSource: shouldIBuyDataSource)
        let pendingVoteStore = PendingVoteStore()

        let groups = InMemoryGroupRepository()
        let voteUseCase: any VoteUseCase = self == .voteFailure
            ? FailingUseCase()
            : VoteUseCaseImpl(repository: shouldIBuyRepository, pendingVotes: pendingVoteStore)

        return GroupHomeViewModel(
            observeVotingSummariesUseCase: self == .loading
                ? EndlessLoadingUseCase()
                : ObserveVotingSummariesUseCaseImpl(repository: shouldIBuyRepository, pendingVotes: pendingVoteStore),
            loadVotingSummariesUseCase: self == .loading
                ? EndlessLoadingUseCase()
                : LoadVotingSummariesUseCaseImpl(repository: shouldIBuyRepository),
            voteUseCase: voteUseCase,
            makeCreateChatViewModel: {
                CreateChatViewModel(createGroupUseCase: CreateGroupUseCaseImpl(repository: groups))
            },
            makeJoinChatViewModel: {
                JoinChatViewModel(joinGroupUseCase: JoinGroupUseCaseImpl(repository: groups))
            },
            makeShouldIBuyDetailViewModel: { id in
                ShouldIBuyDetailViewModel(
                    id: id,
                    observeSummaryUseCase: ObserveSummaryUseCaseImpl(
                        repository: shouldIBuyRepository,
                        pendingVotes: pendingVoteStore
                    ),
                    loadSummaryUseCase: LoadSummaryUseCaseImpl(repository: shouldIBuyRepository),
                    voteUseCase: voteUseCase,
                    fetchCommentsUseCase: FetchCommentsUseCaseImpl(repository: commentRepository),
                    postCommentUseCase: PostCommentUseCaseImpl(repository: commentRepository),
                    deleteCommentUseCase: DeleteCommentUseCaseImpl(repository: commentRepository),
                    closeVoteUseCase: CloseVoteUseCaseImpl(repository: shouldIBuyRepository),
                    deleteShouldIBuyUseCase: DeleteShouldIBuyUseCaseImpl(repository: shouldIBuyRepository)
                )
            }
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
