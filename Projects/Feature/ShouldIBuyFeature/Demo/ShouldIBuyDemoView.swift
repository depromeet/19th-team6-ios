import SwiftUI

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

    /// 구성에 맞는 ViewModel을 만든다.
    /// 더미 글은 메모리 저장소에 넣고, 조회 UseCase가 그 저장소에서 글을 가져온다.
    init(scenario: DemoScenario) {
        let repository = InMemoryShouldIBuyPostRepository(posts: SampleData.posts)
        self._viewModel = State(initialValue: ShouldIBuyDetailViewModel(
            postID: scenario.postID,
            observePostUseCase: ObservePostUseCaseImpl(repository: repository),
            voteUseCase: VoteUseCaseImpl(repository: repository)
        ))
    }

    /// 뷰 본문.
    var body: some View {
        ShouldIBuyDetailView(viewModel: self.viewModel)
    }
}

// MARK: - Preview

#Preview {
    ShouldIBuyDemoView()
}
