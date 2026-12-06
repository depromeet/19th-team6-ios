import SwiftUI

import GroupHomeFeature
import ShouldIBuyDomain
import ShouldIBuyFeature

// MARK: - GroupHomeDemoView

/// 데모 앱 첫 화면. 살까말까 데이터 구성을 나열하고, 고르면 그 구성의 그룹 홈을 띄운다.
struct GroupHomeDemoView: View {

    /// 뷰 본문.
    var body: some View {
        NavigationStack {
            List {
                Section("살까말까 수") {
                    ForEach(DemoScenario.allCases, id: \.self) { scenario in
                        NavigationLink(scenario.title, value: scenario)
                    }
                }
            }
            .navigationTitle("그룹 홈")
            .navigationDestination(for: DemoScenario.self) { scenario in
                ScenarioPage(scenario: scenario)
                    .navigationTitle(scenario.title)
                    .navigationBarTitleDisplayMode(.inline)
            }
        }
    }
}

// MARK: - ScenarioPage

/// 고른 구성의 그룹 홈. 들어올 때마다 ViewModel을 새로 만들어, 투표 결과가 처음 더미로 돌아간다.
/// 카드를 누르면 같은 글 저장소를 쓰는 상세를 상태 기반으로 push한다.
private struct ScenarioPage: View {

    /// 화면에 띄운 동안 유지하는 그룹 홈 ViewModel과 글 저장소.
    @State private var context: DemoContext

    /// 구성을 받아 ViewModel과 글 저장소를 만든다.
    init(scenario: DemoScenario) {
        self._context = State(initialValue: scenario.makeContext())
    }

    /// 뷰 본문.
    var body: some View {
        GroupHomeView(viewModel: self.context.viewModel)
            .navigationDestination(item: Binding(
                get: { self.context.viewModel.selectedPostID },
                set: { self.context.viewModel.selectedPostID = $0 }
            )) { postID in
                DetailPage(postID: postID, repository: self.context.postRepository)
            }
    }
}

// MARK: - DetailPage

/// 고른 글의 상세. 화면이 열릴 때 ViewModel을 한 번만 만든다.
private struct DetailPage: View {

    /// 상세 ViewModel.
    @State private var viewModel: ShouldIBuyDetailViewModel

    /// 글 식별자와 글 저장소로 상세 ViewModel을 만든다.
    init(postID: ShouldIBuyPost.ID, repository: any ShouldIBuyPostRepository) {
        self._viewModel = State(initialValue: ShouldIBuyDetailViewModel(
            postID: postID,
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
    GroupHomeDemoView()
}

#Preview("카드 8개") {
    GroupHomeView(viewModel: DemoScenario.eight.makeViewModel())
}

#Preview("카드 여러 개") {
    GroupHomeView(viewModel: DemoScenario.many.makeViewModel())
}

#Preview("카드 1개") {
    GroupHomeView(viewModel: DemoScenario.single.makeViewModel())
}

#Preview("카드 없음") {
    GroupHomeView(viewModel: DemoScenario.empty.makeViewModel())
}
