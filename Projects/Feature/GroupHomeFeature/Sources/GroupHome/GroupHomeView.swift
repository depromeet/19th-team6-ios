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
                self.scrollContent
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

    /// 탭 아래에서 스크롤되는 영역. 새 고민 권유 배너와 살까말까 카드다.
    private var scrollContent: some View {
        ScrollView {
            VStack(spacing: 0) {
                WritePostBannerView()
                    .padding(.horizontal, .s16)
                    .padding(.vertical, .s12)
                self.cardDeck
            }
            .padding(.bottom, .s24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaPadding(.bottom, GlassAddButton.diameter + Space.s16.rawValue)
    }

    /// 고른 탭의 카드 영역. 목록의 상태에 따라 바뀐다.
    @ViewBuilder
    private var cardDeck: some View {
        switch self.viewModel.loadState {
        case .loading:
            // TODO: 로딩 중 화면이 디자인에 정해지면 그린다. 지금은 비워 둔다.
            EmptyView()
        case let .loaded(summaries):
            let tab = self.viewModel.selectedTab
            self.loadedCardDeck(summaries.filter(tab.contains), tab: tab)
        case .failed:
            // TODO: 에러 화면이 디자인에 정해지면 그린다. 다시 시도 버튼은 `loadIfNeeded()`를 부른다. 지금은 비워 둔다.
            EmptyView()
        }
    }

    /// 탭에 보여 줄 살까말까 카드. 글이 없으면 글 없음 카드를 그린다.
    @ViewBuilder
    private func loadedCardDeck(_ summaries: [ShouldIBuySummary], tab: ShouldIBuyTab) -> some View {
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
