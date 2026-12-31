import SwiftUI

import DesignSystem
import ShouldIBuyDataProvider
import ShouldIBuyDomain
import ShouldIBuyFeature

// MARK: - ShouldIBuyDemoView

/// 데모 앱 첫 화면. 더미 글 구성을 나열하고, 고르면 살까말까 상세로 이동한다.
struct ShouldIBuyDemoView: View {

    /// 뷰 본문.
    var body: some View {
        NavigationStack {
            List(DemoScenario.allCases, id: \.self) { scenario in
                NavigationLink(scenario.title, value: scenario)
            }
            .navigationTitle("살까말까 상세")
            .navigationDestination(for: DemoScenario.self) { scenario in
                ShouldIBuyDemoDetailPage(scenario: scenario)
            }
        }
    }
}

// MARK: - ShouldIBuyDemoDetailPage

/// 고른 구성의 글을 상세 화면으로 보여 준다. 화면이 열릴 때 ViewModel을 한 번만 만든다.
private struct ShouldIBuyDemoDetailPage: View {

    /// 보여 줄 글 구성의 ViewModel.
    @State private var viewModel: ShouldIBuyDetailViewModel

    /// 떠 있는 토스트.
    @State private var toasts: [ToastItem] = []

    /// 글이 든 저장소. 받아 둔 목록에 있는 글만 내보낸다.
    private let repository: PublishingShouldIBuyRepository

    /// 목록으로 돌아가는 동작.
    @Environment(\.dismiss) private var dismiss

    /// 메모리 저장소의 샘플로 구성에 맞는 ViewModel을 만든다.
    init(scenario: DemoScenario) {
        let dataSource = MockShouldIBuyDataSource()
        let repository = PublishingShouldIBuyRepository(dataSource: dataSource)
        self.repository = repository
        let commentRepository = InMemoryShouldIBuyCommentRepository(shouldIBuyDataSource: dataSource)
        let pendingVoteStore = PendingVoteStore()
        self._viewModel = State(initialValue: ShouldIBuyDetailViewModel(
            id: scenario.shouldIBuyID,
            observeSummaryUseCase: scenario == .postLoading
                ? EndlessLoadingUseCase()
                : ObserveSummaryUseCaseImpl(repository: repository, pendingVotes: pendingVoteStore),
            loadSummaryUseCase: scenario == .postLoading
                ? EndlessLoadingUseCase()
                : LoadSummaryUseCaseImpl(repository: repository),
            voteUseCase: VoteUseCaseImpl(repository: repository, pendingVotes: pendingVoteStore),
            fetchCommentsUseCase: scenario == .commentsLoading
                ? EndlessLoadingUseCase()
                : FetchCommentsUseCaseImpl(repository: commentRepository),
            postCommentUseCase: scenario == .commentSendFailure
                ? FirstFailurePostCommentUseCase(base: PostCommentUseCaseImpl(repository: commentRepository))
                : PostCommentUseCaseImpl(repository: commentRepository),
            deleteCommentUseCase: DeleteCommentUseCaseImpl(repository: commentRepository),
            closeVoteUseCase: CloseVoteUseCaseImpl(repository: repository),
            deleteShouldIBuyUseCase: DeleteShouldIBuyUseCaseImpl(repository: repository)
        ))
    }

    /// 뷰 본문.
    var body: some View {
        ShouldIBuyDetailView(viewModel: self.viewModel)
            .toastStack(self.$toasts)
            .environment(\.showToast, ShowToastAction { [toasts = self.$toasts] item in
                toasts.wrappedValue.append(item)
            })
            .onAppear {
                self.viewModel.onClose = { self.dismiss() }
            }
            .task {
                // 앱에서는 홈이 먼저 목록을 받는다.
                try? await self.repository.loadSummaries()
            }
    }
}

// MARK: - Preview

#Preview {
    ShouldIBuyDemoView()
}
