import SwiftUI

import ShouldIBuyDataProvider
import ShouldIBuyDomain
import ShouldIBuyFeature

// MARK: - DetailLoadingScenario

/// 불러오기가 끝나지 않는 상세 구성.
enum DetailLoadingScenario: CaseIterable, Hashable {

    /// 글을 불러오는 중.
    case post

    /// 글은 받았고 댓글을 불러오는 중.
    case comments

    /// 목록에 보이는 이름.
    var title: String {
        switch self {
        case .post: "상세 · 글"
        case .comments: "상세 · 댓글"
        }
    }
}

// MARK: - Identifiable

extension DetailLoadingScenario: Identifiable {

    /// 목록 식별자.
    var id: Self {
        self
    }
}

// MARK: - DetailLoadingPage

/// 스켈레톤이 계속 보이는 살까말까 상세. 뒤로 버튼으로 닫는다.
struct DetailLoadingPage: View {

    /// 화면에 띄운 동안 유지하는 상세 ViewModel.
    @State private var viewModel: ShouldIBuyDetailViewModel

    /// 글이 든 저장소. 받아 둔 목록에 있는 글만 내보낸다.
    private let repository: PublishingShouldIBuyRepository

    /// 데모 목록으로 돌아가는 동작.
    @Environment(\.dismiss) private var dismiss

    /// 구성에 맞는 쪽만 불러오기가 끝나지 않는 ViewModel을 만든다.
    init(scenario: DetailLoadingScenario) {
        let dataSource = MockShouldIBuyDataSource()
        let repository = PublishingShouldIBuyRepository(dataSource: dataSource)
        self.repository = repository
        let commentRepository = InMemoryShouldIBuyCommentRepository(shouldIBuyDataSource: dataSource)
        let pendingVoteStore = PendingVoteStore()
        let isPostLoading = scenario == .post
        self._viewModel = State(initialValue: ShouldIBuyDetailViewModel(
            id: 3,
            observeSummaryUseCase: isPostLoading
                ? EndlessLoadingUseCase()
                : ObserveSummaryUseCaseImpl(repository: repository, pendingVotes: pendingVoteStore),
            loadSummaryUseCase: isPostLoading
                ? EndlessLoadingUseCase()
                : LoadSummaryUseCaseImpl(repository: repository),
            voteUseCase: VoteUseCaseImpl(repository: repository, pendingVotes: pendingVoteStore),
            fetchCommentsUseCase: EndlessLoadingUseCase(),
            postCommentUseCase: PostCommentUseCaseImpl(repository: commentRepository),
            deleteCommentUseCase: DeleteCommentUseCaseImpl(repository: commentRepository),
            closeVoteUseCase: CloseVoteUseCaseImpl(repository: repository),
            deleteShouldIBuyUseCase: DeleteShouldIBuyUseCaseImpl(repository: repository)
        ))
    }

    /// 뷰 본문.
    var body: some View {
        NavigationStack {
            ShouldIBuyDetailView(viewModel: self.viewModel)
        }
        .onAppear {
            self.viewModel.onClose = { self.dismiss() }
        }
        .task {
            // 앱에서는 홈이 먼저 목록을 받는다.
            try? await self.repository.loadSummaries()
        }
    }
}
