import SwiftUI

import DesignSystem
import FeatureUtils
import ShouldIBuyDomain
import ShouldIBuyFeature

// MARK: - GroupHomeView

/// 그룹 홈 화면. 투표 중인 살까말까를 그룹 글과 내 고민으로 나눠 보여 준다.
public struct GroupHomeView: View {

    /// 화면의 상태와 액션. 밖에서 만들어 넣어 준다.
    private let viewModel: GroupHomeViewModel

    /// 새 고민 올리기를 눌렀을 때 할 일.
    private let onCreate: () -> Void

    /// 채팅방 만들기와 들어가기를 고르는 시트를 띄웠는지.
    @State private var showingChatEntry = false

    /// 토스트를 띄우는 함수.
    @Environment(\.showToast) private var showToast

    /// ViewModel과 새 고민을 올릴 때 할 일을 받아 화면을 만든다.
    public init(viewModel: GroupHomeViewModel, onCreate: @escaping () -> Void = {}) {
        self.viewModel = viewModel
        self.onCreate = onCreate
    }

    /// 뷰 본문.
    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                self.topBar
                self.content
            }
            .frame(maxWidth: .infinity)
            .background(.bgSecondary)
            .task {
                await self.load { try await self.viewModel.loadIfNeeded() }
            }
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
            onJoin: { Task { await self.load { try await self.viewModel.reloadAfterJoining() } } }
        )
    }

    /// 위에 고정된 영역. 맨 위 줄과 그룹 / 내 고민 탭이다.
    private var topBar: some View {
        VStack(spacing: 0) {
            GroupHomeHeaderView { self.showingChatEntry = true }
            FilterTabs(selection: self.selectedTab, options: ShouldIBuyTab.allCases, title: self.tabTitle)
        }
        .background(.bgWt)
    }

    /// 탭 아래 영역. 목록의 상태에 따라 통째로 바뀐다.
    @ViewBuilder
    private var content: some View {
        switch self.viewModel.loadState {
        case .loading:
            self.loadingView
        case let .loaded(summaries):
            self.scrollContent(summaries)
                .refreshable { await self.load { try await self.viewModel.reload() } }
        case let .failed(reason):
            LoadFailureView(reason: reason) { await self.load { try await self.viewModel.reload() } }
                .frame(maxHeight: .infinity)
        }
    }

    /// 목록을 처음 불러오는 동안 보이는 배너와 회색 카드.
    private var loadingView: some View {
        // TODO: 확정되지 않은 디자인이다. 로딩 화면이 정해지면 바꾼다.
        self.scrollLayout {
            CardCarousel(
                Array(repeating: .placeholder, count: Layout.skeletonCardCount),
                id: \.shouldIBuy.id,
                selection: .constant(nil),
                hidesPageControl: true
            ) { summary in
                ShouldIBuyCardView(summary: summary) { _ in }
                    .skeleton()
            }
            .padding(.top, .s24)
            .allowsHitTesting(false)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("로딩 중")
        }
    }

    /// 탭 아래에서 스크롤되는 영역. 새 고민 권유 배너와 고른 탭의 살까말까 카드다.
    private func scrollContent(_ summaries: [ShouldIBuySummary]) -> some View {
        let tab = self.viewModel.selectedTab

        return self.scrollLayout {
            self.cardDeck(summaries.filter(tab.contains), tab: tab)
        }
    }

    /// 배너 아래에 카드를 놓고 함께 스크롤하는 틀. 불러오는 동안에도 같은 자리에 놓이게 같이 쓴다.
    private func scrollLayout(@ViewBuilder cards: () -> some View) -> some View {
        ScrollView {
            VStack(spacing: 0) {
                Button(action: self.onCreate) {
                    WritePostBannerView()
                }
                .buttonStyle(.plain)
                .padding(.horizontal, .s16)
                .padding(.vertical, .s12)
                cards()
            }
            .padding(.bottom, .s24)
        }
        .scrollBounceBehavior(.basedOnSize)
        // 앱이 화면 위에 띄우는 `+` 버튼에 내용이 가리지 않게 비운다.
        .safeAreaPadding(.bottom, GlassAddButton.diameter + Space.s16.rawValue)
    }

    /// 탭에 보여 줄 살까말까 카드. 글이 없으면 글 없음 카드를 그린다.
    @ViewBuilder
    private func cardDeck(_ summaries: [ShouldIBuySummary], tab: ShouldIBuyTab) -> some View {
        if summaries.isEmpty {
            VStack(spacing: Layout.pageControlSpacing) {
                ShouldIBuyEmptyCardView(onUpload: self.onCreate)
                PageControl(pageCount: 1, currentIndex: 0)
                    .accessibilityHidden(true)
            }
            .padding(.top, .s32)
        } else {
            CardCarousel(summaries, id: \.shouldIBuy.id, selection: self.currentSummaryID(tab)) { summary in
                self.card(summary)
            }
            // 탭마다 보던 카드가 달라서, 탭을 바꾸면 그 탭의 위치에서 새로 시작한다.
            .id(tab)
            .padding(.top, .s24)
        }
    }

    /// 살까말까 카드 하나. 카드 전체가 상세로 가는 버튼이고, 안의 투표 버튼은 자기 탭을 먼저 받는다.
    private func card(_ summary: ShouldIBuySummary) -> some View {
        ShouldIBuyCardView(summary: summary) { choice in
            Task { await self.vote(choice, id: summary.shouldIBuy.id) }
        }
        .contentShape(.rect(cornerRadius: .r20))
        .onTapGesture {
            self.viewModel.showShouldIBuyDetail(id: summary.shouldIBuy.id)
        }
    }
}

// MARK: - 실패 알림

extension GroupHomeView {

    /// 목록을 불러오고, 실패하면 토스트로 알린다.
    private func load(_ action: () async throws -> Void) async {
        do {
            try await action()
        } catch {
            self.showToast(FailureReason(shouldIBuy: error).toastMessage, kind: .failure)
        }
    }

    /// 투표하고, 실패하면 토스트로 알린다.
    private func vote(_ choice: Vote.Choice, id: ShouldIBuy.ID) async {
        do {
            try await self.viewModel.selectVoteOption(choice, id: id)
        } catch {
            self.showToast("투표하지 못했어요", kind: .failure)
        }
    }
}

// MARK: - 탭과 이동 바인딩

extension GroupHomeView {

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

    /// 고른 탭의 바인딩. 탭을 누르면 ViewModel에 알린다.
    private var selectedTab: Binding<ShouldIBuyTab> {
        Binding(get: { self.viewModel.selectedTab }, set: { self.viewModel.selectTab($0) })
    }

    /// 탭에서 보고 있는 글 ID의 바인딩. ViewModel이 들고 있어 탭을 바꿨다 돌아와도 유지된다.
    private func currentSummaryID(_ tab: ShouldIBuyTab) -> Binding<ShouldIBuy.ID?> {
        Binding(
            get: { self.viewModel.currentSummaryIDs[tab] },
            set: { self.viewModel.currentSummaryIDs[tab] = $0 }
        )
    }

    /// 탭 이름. 글이 없거나 받은 목록이 없으면 개수를 뺀다. 예: 글 3개 → `그룹 3`, 글 없음 → `그룹`
    private func tabTitle(_ tab: ShouldIBuyTab) -> String {
        let name = switch tab {
        case .group: "그룹"
        case .mine: "내 고민"
        }

        guard let count = self.viewModel.summaryCount(in: tab), count > 0 else {
            return name
        }

        return "\(name) \(count.formatted())"
    }
}

// MARK: - Layout

/// 그룹 홈 화면의 Figma 값과 불러오는 동안 보일 카드 수.
private enum Layout {

    static let pageControlSpacing: CGFloat = 57

    static let skeletonCardCount = 3
}
