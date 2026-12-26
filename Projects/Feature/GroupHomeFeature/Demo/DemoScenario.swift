import Foundation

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

    /// 목록과 상세의 댓글이 2초씩 걸리고 처음 한 번 실패한다. 새로고침하면 성공한다.
    case failure

    /// 구성에 해당하는 살까말까. 그룹 글 다음에 내 고민을 둔다.
    var summaries: [ShouldIBuySummary] {
        let samples = InMemoryShouldIBuyRepository.sampleSummaries
        let group = samples.filter { !$0.isMine }
        let mine = samples.filter(\.isMine)
        return switch self {
        case .seven, .failure: group + mine
        case .three: Array(group.prefix(3) + mine.suffix(1))
        case .single: Array(group.prefix(1) + mine.prefix(1))
        case .empty: []
        }
    }

    /// 목록과 내비게이션 바에 보이는 이름.
    var title: String {
        let mineCount = self.summaries.count(where: \.isMine)
        return switch self {
        case .empty: "카드 없음"
        case .failure: "느린 연결 · 처음 한 번 실패"
        case .seven, .three, .single: "그룹 \(self.summaries.count - mineCount)개 · 내 고민 \(mineCount)개"
        }
    }

    /// 이 구성의 더미 데이터로 그룹 홈 ViewModel을 만든다.
    /// 홈과 상세의 UseCase는 같은 메모리 저장소를 쓴다. 상세 ViewModel을 만드는 클로저도 여기서 만들어 넘긴다.
    @MainActor
    func makeViewModel() -> GroupHomeViewModel {
        let shouldIBuyRepository = InMemoryShouldIBuyRepository(summaries: self.summaries)
        let commentRepository = InMemoryShouldIBuyCommentRepository(summaryRepository: shouldIBuyRepository)

        let fails = self == .failure

        let makeShouldIBuyDetailViewModel: @MainActor (ShouldIBuy.ID) -> ShouldIBuyDetailViewModel = { id in
            let fetchComments = FetchCommentsUseCaseImpl(repository: commentRepository)
            return ShouldIBuyDetailViewModel(
                id: id,
                observeSummary: ObserveSummaryUseCaseImpl(repository: shouldIBuyRepository),
                loadSummary: LoadSummaryUseCaseImpl(repository: shouldIBuyRepository),
                vote: VoteUseCaseImpl(repository: shouldIBuyRepository),
                fetchComments: fails ? FailingOnceFetchCommentsUseCase(base: fetchComments) : fetchComments,
                postComment: PostCommentUseCaseImpl(repository: commentRepository),
                deleteComment: DeleteCommentUseCaseImpl(repository: commentRepository),
                closeVote: CloseVoteUseCaseImpl(repository: shouldIBuyRepository),
                deleteShouldIBuy: DeleteShouldIBuyUseCaseImpl(repository: shouldIBuyRepository)
            )
        }

        let observeVotingSummaries = ObserveVotingSummariesUseCaseImpl(repository: shouldIBuyRepository)
        let failingOnce = FailingOnceVotingSummaries()

        return GroupHomeViewModel(
            observeVotingSummaries: fails ? failingOnce.observing(observeVotingSummaries) : observeVotingSummaries,
            loadVotingSummaries: fails
                ? failingOnce
                : LoadVotingSummariesUseCaseImpl(repository: shouldIBuyRepository),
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
