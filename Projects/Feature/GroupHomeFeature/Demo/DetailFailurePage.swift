import SwiftUI

import ShouldIBuyDataProvider
import ShouldIBuyDomain
import ShouldIBuyFeature

// MARK: - DetailFailureScenario

/// 모든 동작이 실패하는 상세 구성. 글쓴이에 따라 할 수 있는 동작이 달라 둘로 나눈다.
enum DetailFailureScenario: CaseIterable, Hashable {

    /// 남의 글.
    case others

    /// 내 댓글이 달린 내 글.
    case mine

    /// 목록에 보이는 이름. 그 화면에서 실패시켜 볼 수 있는 동작이다.
    var title: String {
        switch self {
        case .others: "상세(남의 글) · 투표, 댓글 보내기, 새로고침"
        case .mine: "상세(내 글) · 마감, 글 삭제, 댓글 삭제"
        }
    }

    /// 구성에 해당하는 샘플 글의 식별자.
    var shouldIBuyID: ShouldIBuy.ID {
        switch self {
        case .others: 3
        case .mine: 0
        }
    }
}

// MARK: - DetailFailurePage

/// 글과 댓글은 보이지만 그 뒤의 모든 동작이 실패하는 상세. 들어올 때 최신 글 조회도 실패해 토스트가 한 번 뜬다.
struct DetailFailurePage: View {

    /// 화면에 띄운 동안 유지하는 상세 ViewModel.
    @State private var viewModel: ShouldIBuyDetailViewModel

    /// 글이 든 저장소. 받아 둔 목록에 있는 글만 내보낸다.
    private let repository: PublishingShouldIBuyRepository

    /// 데모 목록으로 돌아가는 동작.
    @Environment(\.dismiss) private var dismiss

    /// 구독과 첫 댓글 조회만 되는 ViewModel을 만든다.
    init(scenario: DetailFailureScenario) {
        let dataSource = MockShouldIBuyDataSource()
        let repository = PublishingShouldIBuyRepository(dataSource: dataSource)
        self.repository = repository
        let commentRepository = InMemoryShouldIBuyCommentRepository(shouldIBuyDataSource: dataSource)
        let pendingVoteStore = PendingVoteStore()
        let failingUseCase = FailingUseCase()
        self._viewModel = State(initialValue: ShouldIBuyDetailViewModel(
            id: scenario.shouldIBuyID,
            observeSummaryUseCase: ObserveSummaryUseCaseImpl(repository: repository, pendingVotes: pendingVoteStore),
            loadSummaryUseCase: failingUseCase,
            voteUseCase: failingUseCase,
            fetchCommentsUseCase: FailingRefetchCommentsUseCase(
                first: FetchCommentsUseCaseImpl(repository: commentRepository)
            ),
            postCommentUseCase: failingUseCase,
            deleteCommentUseCase: failingUseCase,
            closeVoteUseCase: failingUseCase,
            deleteShouldIBuyUseCase: failingUseCase
        ))
    }

    /// 뷰 본문.
    var body: some View {
        ShouldIBuyDetailView(viewModel: self.viewModel)
            .demoToasts()
            .onAppear {
                self.viewModel.onClose = { self.dismiss() }
            }
            .task {
                // 앱에서는 홈이 먼저 목록을 받는다.
                try? await self.repository.loadSummaries()
            }
    }
}
