import SwiftUI

import GroupDataProvider
import GroupDomain
import GroupHomeFeature

// MARK: - GroupHomeDemoView

/// 데모 앱 첫 화면. 살까말까 데이터 구성을 나열하고, 고르면 그 구성의 그룹 홈을 전체 화면으로 띄운다.
/// 그룹 홈이 자기 `NavigationStack`을 가지므로 push하지 않는다.
struct GroupHomeDemoView: View {

    /// 데모 목록에서 채팅방 선택 시트를 연다.
    @State private var showingChatEntry = false

    /// 데모에서 생성한 방과 초대받은 방을 함께 보관한다.
    @State private var repository = InMemoryGroupRepository()

    /// 마지막으로 참여한 그룹을 표시한다.
    @State private var group: GroupSummary?

    /// 지금 띄운 데이터 구성.
    @State private var scenario: DemoScenario?

    /// 지금 띄운 상세 로딩 구성.
    @State private var detailLoading: DetailLoadingScenario?

    /// 뷰 본문.
    var body: some View {
        NavigationStack {
            List {
                Section("채팅방 · 데모 초대코드 \(InMemoryGroupRepository.sampleInviteCode)") {
                    Button("채팅방 만들기 또는 들어가기") { self.showingChatEntry = true }
                    if let group { Text(group.name) }
                }

                Section("살까말까") {
                    ForEach(DemoScenario.allCases.filter { ![.loading, .voteFailure].contains($0) }) { scenario in
                        Button(scenario.title) {
                            self.scenario = scenario
                        }
                    }
                }
                Section("스켈레톤") {
                    Button("그룹 홈") {
                        self.scenario = .loading
                    }
                    ForEach(DetailLoadingScenario.allCases) { scenario in
                        Button(scenario.title) {
                            self.detailLoading = scenario
                        }
                    }
                }
                Section("에러 토스트") {
                    Button(DemoScenario.voteFailure.title) {
                        self.scenario = .voteFailure
                    }
                    ForEach(DetailFailureScenario.allCases, id: \.self) { scenario in
                        NavigationLink(scenario.title, value: scenario)
                    }
                }
            }
            .foregroundStyle(.primary)
            .navigationTitle("그룹 홈")
            .navigationDestination(for: DetailFailureScenario.self) { scenario in
                DetailFailurePage(scenario: scenario)
            }
        }
        .fullScreenCover(item: self.$scenario) { scenario in
            ScenarioPage(scenario: scenario)
                .overlay(alignment: .bottomLeading) {
                    Button("닫기", systemImage: "xmark") {
                        self.scenario = nil
                    }
                    .labelStyle(.iconOnly)
                    .foregroundStyle(.secondary)
                    .frame(width: 44, height: 44)
                    .padding(.leading, 8)
                }
        }
        .fullScreenCover(item: self.$detailLoading) { scenario in
            DetailLoadingPage(scenario: scenario)
        }
        .chatEntry(
            isPresented: self.$showingChatEntry,
            makeCreate: {
                CreateChatViewModel(createGroupUseCase: CreateGroupUseCaseImpl(repository: self.repository))
            },
            makeJoin: {
                JoinChatViewModel(joinGroupUseCase: JoinGroupUseCaseImpl(repository: self.repository))
            },
            onSuccess: { self.group = $0 }
        )
    }
}

// MARK: - ScenarioPage

/// 고른 구성의 그룹 홈. 띄울 때마다 ViewModel을 새로 만들어, 투표 결과가 처음 더미로 돌아간다.
private struct ScenarioPage: View {

    /// 화면에 띄운 동안 유지하는 그룹 홈 ViewModel.
    @State private var viewModel: GroupHomeViewModel

    /// 구성을 받아 ViewModel을 만든다.
    init(scenario: DemoScenario) {
        self._viewModel = State(initialValue: scenario.makeViewModel())
    }

    /// 뷰 본문.
    var body: some View {
        GroupHomeView(viewModel: self.viewModel)
            .demoToasts()
    }
}

// MARK: - Preview

#Preview {
    GroupHomeDemoView()
}

#Preview("그룹 7개") {
    GroupHomeView(viewModel: DemoScenario.seven.makeViewModel())
}

#Preview("그룹 3개") {
    GroupHomeView(viewModel: DemoScenario.three.makeViewModel())
}

#Preview("그룹 1개") {
    GroupHomeView(viewModel: DemoScenario.single.makeViewModel())
}

#Preview("카드 없음") {
    GroupHomeView(viewModel: DemoScenario.empty.makeViewModel())
}
