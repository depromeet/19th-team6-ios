import Foundation

import GroupHomeFeature
import ShouldIBuyDataProvider
import ShouldIBuyDomain
import ShouldIBuyFeature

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
            Array(MockShouldIBuyDataSource.sampleSummaries.prefix(8))
        case .many:
            Array(MockShouldIBuyDataSource.sampleSummaries.prefix(3))
        case .single:
            Array(MockShouldIBuyDataSource.sampleSummaries.prefix(1))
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
    @MainActor
    func makeViewModel() -> GroupHomeViewModel {
        let shouldIBuyDataSource = MockShouldIBuyDataSource(summaries: self.summaries)
        let shouldIBuyRepository = PublishingShouldIBuyRepository(dataSource: shouldIBuyDataSource)
        let commentRepository = InMemoryShouldIBuyCommentRepository(shouldIBuyDataSource: shouldIBuyDataSource)

        return GroupHomeViewModel(
            observeVotingSummariesUseCase: ObserveVotingSummariesUseCaseImpl(repository: shouldIBuyRepository),
            loadVotingSummariesUseCase: LoadVotingSummariesUseCaseImpl(repository: shouldIBuyRepository),
            voteUseCase: VoteUseCaseImpl(repository: shouldIBuyRepository),
            makeShouldIBuyDetailViewModel: { id in
                ShouldIBuyDetailViewModel(
                    id: id,
                    observeSummaryUseCase: ObserveSummaryUseCaseImpl(repository: shouldIBuyRepository),
                    loadSummaryUseCase: LoadSummaryUseCaseImpl(repository: shouldIBuyRepository),
                    voteUseCase: VoteUseCaseImpl(repository: shouldIBuyRepository),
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
