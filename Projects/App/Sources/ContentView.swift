import SwiftUI

import DesignSystem
import GroupHomeFeature
import LedgerFeature
import ShouldIBuyCreateFeature

// MARK: - ContentView

/// 앱의 루트 화면. 탭을 나누고 받은 화면 상태로 기능 화면을 그린다.
struct ContentView: View {

    /// 지금 보이는 탭.
    @State private var selectedTab: AppTab = .ledger

    @State private var isMenuOpen = false

    /// 앱 전체 토스트 목록. 화면 바깥에서 한 번만 그려서 탭이나 화면을 옮겨도 떠 있던 토스트가 이어진다.
    @State private var toasts: [ToastItem] = []

    /// 탭 내용의 아래 안전 영역 높이. 탭바까지 포함한다.
    @State private var tabBottomInset: CGFloat = 0

    /// 내역추가 화면의 아래 안전 영역 높이. 키보드가 올라오면 키보드까지 포함한다.
    @State private var addTransactionBottomInset: CGFloat = 0

    /// 내역추가 화면을 열 때 넘기는 기록할 날짜. 열지 않았으면 `nil`이다.
    @State private var addTransactionDate: Date?

    @State private var composer: ShouldIBuyViewModel?
    @State private var didPublishVote = false

    /// 가계부 홈 상태.
    let ledgerHomeViewModel: LedgerHomeViewModel

    /// 그룹 홈 상태.
    let groupHomeViewModel: GroupHomeViewModel

    /// 기록할 날짜를 받아 내역추가 화면의 상태를 만든다.
    let makeAddTransactionViewModel: (Date) -> AddTransactionViewModel

    /// 새 글마다 별도 작성 상태를 만든다.
    let makeComposer: (Bool) -> ShouldIBuyViewModel

    var body: some View {
        NavigationStack {
            TabView(selection: self.$selectedTab) {
                Tab(value: AppTab.ledger) {
                    self.tabContent { LedgerHomeView(viewModel: self.ledgerHomeViewModel) }
                } label: {
                    self.tabLabel("가계부", icon: self.selectedTab == .ledger ? .walletFill : .wallet)
                }

                Tab(value: AppTab.group) {
                    self.tabContent {
                        GroupHomeView(viewModel: self.groupHomeViewModel) {
                            self.composer = self.makeComposer(false)
                        }
                    }
                } label: {
                    self.tabLabel("그룹", icon: self.selectedTab == .group ? .peopleFill : .people)
                }

                Tab(value: AppTab.community) {
                    self.tabContent { CommunityPlaceholderView() }
                } label: {
                    self.tabLabel("커뮤니티", icon: .chat)
                }

                Tab(value: AppTab.my) {
                    self.tabContent { MyPlaceholderView() }
                } label: {
                    self.tabLabel("마이", icon: self.selectedTab == .my ? .personFill : .person)
                }
            }
            .tint(.textIconPrimaryBk)
            .accessibilityHidden(self.isMenuOpen)
            .overlay {
                if self.showsFloatingMenu {
                    self.floatingMenu
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: self.$addTransactionDate) { date in
                AddTransactionView(viewModel: self.makeAddTransactionViewModel(date)) { recordDate in
                    // 기록한 내역이 바로 보이도록 가계부 홈을 그 날짜로 옮긴다.
                    Task { await self.ledgerHomeViewModel.selectDate(recordDate) }
                }
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.safeAreaInsets.bottom
                } action: { bottomInset in
                    self.addTransactionBottomInset = bottomInset
                }
            }
        }
        .overlay { self.toastLayer }
        .fullScreenCover(item: self.$composer, onDismiss: {
            guard self.didPublishVote else { return }
            self.didPublishVote = false
            self.showToast("살까말까를 올렸어요")
        }) { model in
            ShouldIBuyCreateView(viewModel: model) {
                self.didPublishVote = true
            }
        }
        .environment(\.showToast, self.showToast)
    }

    /// 공통 `+` 버튼을 보일지. 가계부 탭과, 상세로 이동하지 않은 그룹 탭에서만 보인다.
    private var showsFloatingMenu: Bool {
        switch self.selectedTab {
        case .ledger:
            true
        case .group:
            !self.groupHomeViewModel.isShowingDestination
        case .community, .my:
            false
        }
    }

    /// 배경과 버튼의 크기를 분리해 메뉴를 펼쳐도 버튼 중심이 움직이지 않는다.
    private var floatingMenu: some View {
        ZStack(alignment: .bottomTrailing) {
            Color.black.opacity(self.isMenuOpen ? 0.5 : 0)
                .contentShape(Rectangle())
                .onTapGesture { self.isMenuOpen = false }
                .allowsHitTesting(self.isMenuOpen)
                .accessibilityHidden(true)

            if self.isMenuOpen {
                VStack(spacing: .s8) {
                    self.menuGroup {
                        self.menuRow("살까말까 물어보기", icon: .fabSalkka) {
                            self.composer = self.makeComposer(false)
                        }
                        self.menuRow("뭐살까 물어보기", icon: .fabShopping) {
                            self.composer = self.makeComposer(true)
                        }
                    }
                    self.menuGroup {
                        self.menuRow("지출 기록하기", icon: .fabReceipt) {
                            self.startAddingTransaction()
                        }
                    }
                }
                .frame(width: 188)
                .transition(.identity)
                .padding(.bottom, GlassAddButton.diameter + Space.s12.rawValue)
                .padding(.trailing, .s24)
                .padding(.bottom, Self.tabBarClearance)
            }

            Button {
                self.isMenuOpen.toggle()
            } label: {
                IconView(.plus, size: .s28)
                    .rotationEffect(.degrees(self.isMenuOpen ? 45 : 0))
                    .scaleEffect(self.isMenuOpen ? 1.21 : 1)
                    .foregroundStyle(self.isMenuOpen ? Color.brand500 : Color.textIconPrimaryWt)
                    .frame(width: GlassAddButton.diameter, height: GlassAddButton.diameter)
                    .background(self.isMenuOpen ? Color.brand100 : Color.brand500, in: Circle())
                    .contentShape(Circle())
                    .shadow(color: .black.opacity(0.08), radius: 2, y: 4)
            }
            // 내용 위에 떠 있어 흐려지면 뒤가 비치므로 `.dsPlain`을 쓰지 않는다.
            .buttonStyle(.plain)
            .accessibilityLabel(self.isMenuOpen ? "메뉴 닫기" : "추가 메뉴 열기")
            .padding(.trailing, .s24)
            .padding(.bottom, Self.tabBarClearance)
        }
        .ignoresSafeArea()
        .dsAnimation(.expand, value: self.isMenuOpen)
        .accessibilityAction(.escape) { self.isMenuOpen = false }
    }

    /// 홈 인디케이터를 포함한 시안의 탭바 높이.
    private static let tabBarClearance: CGFloat = 95

    private func menuGroup(@ViewBuilder content: () -> some View) -> some View {
        VStack(spacing: 0, content: content)
            .padding(.s8)
            .background(.bgWt, in: RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.02), radius: 2, y: 4)
    }

    private func menuRow(_ title: String, icon: Icon, action: (() -> Void)? = nil) -> some View {
        Button {
            self.isMenuOpen = false
            if let action {
                action()
            } else {
                self.showToast("준비 중인 기능이에요")
            }
        } label: {
            HStack(spacing: .s12) {
                IconView(icon, size: .s24)
                Text(title)
                    .typography(.body3, weight: .medium)
                    .foregroundStyle(.textIconPrimaryBk)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.s8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.dsPlain)
    }

    /// 내역추가 화면을 연다. 가계부 탭에서는 보고 있던 날짜로, 다른 탭에서는 오늘로 시작한다.
    private func startAddingTransaction() {
        self.addTransactionDate = self.selectedTab == .ledger ? self.ledgerHomeViewModel.selectedDate : Date()
    }

    /// 탭 내용에 탭마다 공통으로 붙는 것을 붙인다. 지금은 토스트를 띄울 높이를 재는 일.
    /// 탭바를 포함한 안전 영역은 탭 안쪽에서만 알 수 있다.
    private func tabContent(@ViewBuilder _ content: () -> some View) -> some View {
        content()
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.safeAreaInsets.bottom
            } action: { bottomInset in
                self.tabBottomInset = bottomInset
            }
    }

    /// 앱 전체 토스트를 그리는 층. 지금 보이는 화면의 아래 안전 영역 바로 위에 띄운다.
    private var toastLayer: some View {
        Color.clear
            .toastStack(self.$toasts)
            .padding(.bottom, self.addTransactionDate == nil ? self.tabBottomInset : self.addTransactionBottomInset)
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }

    /// 토스트 목록에 문구를 넣는 함수. 탭 안 화면들이 `@Environment(\.showToast)`로 꺼내 쓴다.
    private var showToast: ShowToastAction {
        ShowToastAction { [toasts = self.$toasts] message in
            toasts.wrappedValue.append(ToastItem(message: message))
        }
    }

    /// 탭 칸의 이름과 아이콘을 표시한다.
    private func tabLabel(_ title: String, icon: Icon) -> some View {
        Label {
            Text(title)
        } icon: {
            Image(icon: icon, size: .s24)
        }
    }
}

// MARK: - AppTab

/// 탭바의 칸.
private enum AppTab: Hashable {

    /// 가계부.
    case ledger

    /// 그룹.
    case group

    /// 커뮤니티.
    case community

    /// 마이.
    case my
}

// MARK: - CommunityPlaceholderView

// TODO: 커뮤니티 화면이 생기면 이 임시 뷰를 교체하기. 지금은 일단 여기 둔다.
private struct CommunityPlaceholderView: View {

    var body: some View {
        Text("커뮤니티")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - MyPlaceholderView

// TODO: 커뮤니티 화면이 생기면 이 임시 뷰를 교체하기. 지금은 일단 여기 둔다.
private struct MyPlaceholderView: View {

    var body: some View {
        Text("마이")
    }
}

#Preview {
    let container = DIContainer()
    container.registerAppDependencies()

    return ContentView(
        ledgerHomeViewModel: container.resolve(LedgerHomeViewModel.self),
        groupHomeViewModel: container.resolve(GroupHomeViewModel.self),
        makeAddTransactionViewModel: { container.makeAddTransactionViewModel(recordDate: $0) },
        makeComposer: container.makeComposer(comparison:)
    )
}
