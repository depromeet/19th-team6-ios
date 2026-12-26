import SwiftUI

import DesignSystem
import ShouldIBuyDomain
import ShouldIBuyFeature

// MARK: - GroupHomeView

/// 그룹 홈 화면. 투표 중인 살까말까를 그룹 글과 내 고민으로 나눠 보여 준다.
public struct GroupHomeView: View {

    /// 화면의 상태와 액션. 밖에서 만들어 넣어 준다.
    private let viewModel: GroupHomeViewModel

    /// ViewModel을 받아 화면을 만든다.
    public init(viewModel: GroupHomeViewModel) {
        self.viewModel = viewModel
    }

    /// 뷰 본문.
    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                self.topBar
                self.content
            }
            .background(.bgSecondary)
            .overlay(alignment: .bottomTrailing) {
                self.writePostButton
            }
            .task {
                await self.viewModel.loadIfNeeded()
            }
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(item: self.destination) { destination in
                switch destination {
                case let .shouldIBuyDetail(detailViewModel):
                    ShouldIBuyDetailView(viewModel: detailViewModel)
                }
            }
        }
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

    /// 위에 고정된 영역. 맨 위 줄과 그룹 / 내 고민 탭이다.
    private var topBar: some View {
        VStack(spacing: 0) {
            GroupHomeHeaderView()
            FilterTabs(selection: self.selectedTab, options: ShouldIBuyTab.allCases, title: self.tabTitle)
        }
        .background(.bgWt)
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

    /// 탭 아래 영역. 목록의 상태에 따라 통째로 바뀌고, 배너와 카드는 목록을 받은 뒤에만 보인다.
    @ViewBuilder
    private var content: some View {
        switch self.viewModel.loadState {
        case .loading:
            self.loadingView
        case let .loaded(summaries):
            self.scrollContent(summaries)
        case .failed:
            self.failureView
        }
    }

    /// 보여 줄 목록 없이 불러오는 동안 탭 아래 가운데에 도는 스피너.
    private var loadingView: some View {
        // TODO: 확정되지 않은 디자인이다. 로딩 화면이 정해지면 바꾼다.
        ProgressView()
            .accessibilityLabel("로딩 중")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// 목록을 받지 못했을 때 탭 아래 가운데에 보이는 문구와 새로고침 버튼.
    private var failureView: some View {
        // TODO: 확정되지 않은 디자인이다. 실패 화면이 정해지면 바꾼다.
        VStack(spacing: .s16) {
            Text("로딩 실패")
            Button("새로고침") {
                Task { await self.viewModel.loadIfNeeded() }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// 탭 아래에서 스크롤되는 영역. 새 고민 권유 배너와 고른 탭의 살까말까 카드다.
    private func scrollContent(_ summaries: [ShouldIBuySummary]) -> some View {
        let tab = self.viewModel.selectedTab

        return ScrollView {
            VStack(spacing: 0) {
                WritePostBannerView()
                    .padding(.horizontal, .s16)
                    .padding(.vertical, .s12)
                self.cardDeck(summaries.filter(tab.contains), tab: tab)
            }
            .padding(.bottom, .s24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaPadding(.bottom, GlassAddButton.diameter + Space.s16.rawValue)
    }

    /// 탭에 보여 줄 살까말까 카드. 글이 없으면 글 없음 카드를 그린다.
    @ViewBuilder
    private func cardDeck(_ summaries: [ShouldIBuySummary], tab: ShouldIBuyTab) -> some View {
        if summaries.isEmpty {
            VStack(spacing: Layout.pageControlSpacing) {
                ShouldIBuyEmptyCardView(onUpload: self.viewModel.startWritingPost)
                PageControl(pageCount: 1, currentIndex: 0)
                    .accessibilityHidden(true)
            }
            .padding(.top, .s32)
        } else {
            CardCarousel(summaries, index: self.currentIndex(tab)) { summary in
                self.card(summary)
            }
            // 탭마다 보던 카드가 달라서, 탭을 바꾸면 그 탭의 위치에서 새로 시작한다.
            .id(tab)
            .padding(.top, .s24)
        }
    }

    /// 탭에서 보고 있는 카드 위치의 바인딩. ViewModel이 들고 있어 탭을 바꿨다 돌아와도 유지된다.
    private func currentIndex(_ tab: ShouldIBuyTab) -> Binding<Int> {
        Binding(
            get: { self.viewModel.currentIndexes[tab, default: 0] },
            set: { self.viewModel.currentIndexes[tab] = $0 }
        )
    }

    /// 살까말까 카드 하나. 카드 전체가 상세로 가는 버튼이고, 안의 투표 버튼은 자기 탭을 먼저 받는다.
    private func card(_ summary: ShouldIBuySummary) -> some View {
        ShouldIBuyCardView(summary: summary) { choice in
            Task { await self.viewModel.selectVoteOption(choice, id: summary.shouldIBuy.id) }
        }
        .contentShape(.rect(cornerRadius: .r20))
        .onTapGesture {
            self.viewModel.showShouldIBuyDetail(id: summary.shouldIBuy.id)
        }
    }

    /// 오른쪽 아래에 떠 있는 글 작성 버튼.
    private var writePostButton: some View {
        GlassAddButton(
            accessibilityLabel: "살까말까 글 작성",
            tint: .brand500,
            action: self.viewModel.startWritingPost
        )
        .padding(.bottom, .s16)
        .padding(.trailing, .s24)
    }
}

// MARK: - Layout

/// 그룹 홈 화면의 Figma 값.
private enum Layout {

    static let pageControlSpacing: CGFloat = 57
}
