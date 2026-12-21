import SwiftUI

import GroupDataProvider
import GroupDomain
import ShouldIBuyDataProvider
import ShouldIBuyDomain
import ShouldIBuyFeature
import UserDataProvider
import UserDomain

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

    /// 목록으로 돌아가는 동작.
    @Environment(\.dismiss) private var dismiss

    /// 구성에 맞는 ViewModel을 만든다.
    /// 메모리 저장소의 샘플을 쓴다.
    init(scenario: DemoScenario) {
        let repository = InMemoryShouldIBuyRepository()
        let commentRepository = InMemoryShouldIBuyCommentRepository(summaryRepository: repository)
        self._viewModel = State(initialValue: ShouldIBuyDetailViewModel(
            id: scenario.shouldIBuyID,
            observeSummary: ObserveSummaryUseCaseImpl(repository: repository),
            refreshSummary: RefreshSummaryUseCaseImpl(repository: repository),
            vote: VoteUseCaseImpl(repository: repository),
            fetchUserProfile: FetchUserProfileUseCaseImpl(repository: InMemoryUserProfileRepository()),
            fetchUserProfiles: FetchUserProfilesUseCaseImpl(repository: InMemoryUserProfileRepository()),
            fetchCommonGroups: FetchCommonGroupsUseCaseImpl(repository: InMemoryGroupRepository()),
            fetchComments: FetchCommentsUseCaseImpl(repository: commentRepository),
            postComment: PostCommentUseCaseImpl(commentRepository: commentRepository, shouldIBuyRepository: repository)
        ))
    }

    /// 뷰 본문.
    var body: some View {
        ShouldIBuyDetailView(viewModel: self.viewModel)
            .onAppear {
                self.viewModel.onClose = { self.dismiss() }
            }
    }
}

// MARK: - Preview

#Preview {
    ShouldIBuyDemoView()
}
