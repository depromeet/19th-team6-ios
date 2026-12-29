import SwiftUI

import DesignSystem
import FeatureUtils
import ShouldIBuyDomain
import ShouldIBuyFeature

// MARK: - GroupHomeView

/// 그룹 홈 화면. 투표 중인 살까말까를 보여 준다.
public struct GroupHomeView: View {

    /// 화면의 상태와 액션. 밖에서 만들어 넣어 준다.
    private let viewModel: GroupHomeViewModel
    @Environment(\.showToast) private var showToast

    /// 작성 버튼을 누르면 상위 화면에 알린다.
    private let onCreate: () -> Void

    @State private var showingChatEntry = false

    public init(viewModel: GroupHomeViewModel, onCreate: @escaping () -> Void = {}) {
        self.viewModel = viewModel
        self.onCreate = onCreate
    }

    /// 뷰 본문.
    public var body: some View {
        NavigationStack {
            self.scrollContent
                .toolbarVisibility(.hidden, for: .navigationBar)
                .navigationDestination(item: self.destination) { destination in
                    switch destination {
                    case let .shouldIBuyDetail(detailViewModel):
                        ShouldIBuyDetailView(viewModel: detailViewModel)
                    }
                }
        }
        .chatEntry(
            isPresented: self.$showingChatEntry,
            makeCreate: self.viewModel.makeCreateChatViewModel,
            makeJoin: self.viewModel.makeJoinChatViewModel,
            onJoin: { Task { await self.viewModel.reloadAfterJoining() } }
        )
    }

    /// 이동 상태의 바인딩. 화면이 닫히면 ViewModel에 알린다.
    private var destination: Binding<GroupHomeViewModel.Destination?> {
        Binding(
            get: { self.viewModel.destination },
            set: { destination in
                if destination == nil {
                    self.viewModel.closeDestination()
                }
            }
        )
    }

    /// 제목과 살까말까 섹션.
    private var scrollContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("그룹")
                        .typography(.title3, weight: .semibold)
                    Spacer()
                    Button { self.showingChatEntry = true } label: {
                        Image("chat_entry_add", bundle: .module)
                            .resizable()
                            .scaledToFit()
                            .frame(width: Space.s24.rawValue, height: Space.s24.rawValue)
                            .accessibilityHidden(true)
                            .padding(.s8)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("채팅방 만들기 또는 들어가기")
                }
                .foregroundStyle(.textIconPrimaryBk)
                .padding(.horizontal, .s16)
                .frame(minHeight: Constants.titleHeight)
                FilterTabs(selection: self.selectedTab, options: ShouldIBuyTab.allCases, title: self.tabTitle)
                self.section
                    .padding(.bottom, .s24)
            }
        }
        .safeAreaPadding(.bottom, GlassAddButton.diameter + Space.s16.rawValue)
        .background(.bgPrimary)
        .onChange(of: self.viewModel.errorMessage) {
            guard let message = self.viewModel.errorMessage else { return }
            self.showToast(message)
            self.viewModel.dismissError()
        }
        .refreshable { await self.viewModel.reload() }
        .task {
            await self.viewModel.loadIfNeeded()
        }
    }

    /// 고른 탭의 바인딩. 탭을 누르면 ViewModel에 알린다.
    private var selectedTab: Binding<ShouldIBuyTab> {
        Binding(get: { self.viewModel.selectedTab }, set: { self.viewModel.selectTab($0) })
    }

    /// 탭 이름. 글이 없거나 받은 목록이 없으면 개수를 뺀다. 예: 글 3개 → `그룹 3`, 글 없음 → `그룹`
    private func tabTitle(_ tab: ShouldIBuyTab) -> String {
        let name = switch tab {
        case .group: "그룹"
        case .mine: "내 고민"
        }
        guard let count = self.viewModel.summaryCount(in: tab), count > 0 else { return name }

        return "\(name) \(count.formatted())"
    }

    /// 제목 줄과 살까말까 카드. 위에서 아래로 옅어지는 배경을 깐다.
    private var section: some View {
        VStack(spacing: 0) {
            self.sectionHeader
                .padding(.horizontal, .s20)
                .padding(.top, .s8)
                .padding(.bottom, .s12)
            switch self.viewModel.loadState {
            case .loading:
                ProgressView().accessibilityLabel("로딩 중")
            case .failed:
                VStack(spacing: .s16) {
                    Text("목록을 불러오지 못했어요.")
                    Button("새로고침") {
                        Task { await self.viewModel.loadIfNeeded() }
                    }
                }
            case .loaded:
                ShouldIBuyCardView(viewModel: self.viewModel, onCreate: self.onCreate)
            }
        }
        .padding(.top, .s12)
        .padding(.bottom, .s8)
        .background(
            LinearGradient(
                colors: [GroupHomeUnlistedValue.sectionGradientTop, .bgPrimary],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }

    /// 섹션 제목. 받아 오기 전이거나 살까말까가 없으면 숫자를 붙이지 않는다.
    private var sectionHeader: some View {
        HStack(spacing: .s4) {
            self.titleText("투표중인 살까말까")
            if let count = self.viewModel.summaries?.count, count > 0 {
                Text(count, format: .number)
                    .typography(.body2, weight: .medium)
                    .foregroundStyle(.brand600)
            }
            Spacer(minLength: 0)
        }
        .lineLimit(1)
        .minimumScaleFactor(Constants.sectionTitleMinimumScale)
        .accessibilityElement(children: .combine)
    }

    /// 섹션 제목 글자.
    private func titleText(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .typography(.body2, weight: .semibold)
            .foregroundStyle(.textIconPrimaryBk)
    }
}

// MARK: - GroupHomeView.Constants

private extension GroupHomeView {

    /// 그룹 홈 화면의 크기와 색.
    enum Constants {

        /// 상단 제목 영역의 높이.
        static let titleHeight = 54.0

        /// 섹션 제목이 한 줄에 들어가지 않을 때 줄일 수 있는 글자 크기 비율.
        static let sectionTitleMinimumScale = 0.7
    }
}
