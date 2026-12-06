import GroupHomeFeature
import SwiftUI

// MARK: - GroupHomeDemoView

/// 살까말까 수를 바꿔 가며 그룹 홈을 확인하는 데모 화면.
struct GroupHomeDemoView: View {

    /// 더미 데이터 구성과 ViewModel.
    @Bindable var model: GroupHomeDemoModel

    /// 뷰 본문.
    var body: some View {
        GroupHomeView(viewModel: self.model.viewModel)
            .id(self.model.scenario)
            .overlay(alignment: .topTrailing) {
                self.scenarioMenu
            }
    }

    /// 더미 데이터 구성을 고르는 메뉴.
    private var scenarioMenu: some View {
        Menu {
            Picker("살까말까 수", selection: self.$model.scenario) {
                ForEach(DemoScenario.allCases, id: \.self) { scenario in
                    Text("카드 \(scenario.posts.count)개").tag(scenario)
                }
            }
        } label: {
            Image(systemName: "slider.horizontal.3")
                .padding(12)
        }
        .padding(.trailing, 8)
        .accessibilityLabel("더미 데이터 선택")
    }
}

// MARK: - Preview

#Preview("카드 8개") {
    GroupHomeView(viewModel: GroupHomeDemoModel.makeViewModel(posts: DemoScenario.eight.posts))
}

#Preview("카드 여러 개") {
    GroupHomeView(viewModel: GroupHomeDemoModel.makeViewModel(posts: DemoScenario.many.posts))
}

#Preview("카드 1개") {
    GroupHomeView(viewModel: GroupHomeDemoModel.makeViewModel(posts: DemoScenario.single.posts))
}

#Preview("카드 없음") {
    GroupHomeView(viewModel: GroupHomeDemoModel.makeViewModel(posts: DemoScenario.empty.posts))
}
