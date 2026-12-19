import SwiftUI

import DesignSystem
import GroupHomeFeature
import LedgerFeature
import VoteCreateFeature

// MARK: - ContentView

/// 앱의 루트 화면. 탭을 나누고 받은 화면 상태로 기능 화면을 그린다.
struct ContentView: View {

    /// 지금 보이는 탭.
    @State private var selectedTab: AppTab = .ledger

    /// 앱 전체 토스트 목록. 탭마다 같은 목록을 그려서 탭을 바꿔도 떠 있던 토스트가 이어진다.
    @State private var toasts: [ToastItem] = []

    /// 가계부 홈 상태.
    let ledgerHomeViewModel: LedgerHomeViewModel

    /// 그룹 홈 상태.
    let groupHomeViewModel: GroupHomeViewModel

    /// 새 글마다 별도 작성 상태를 만든다.
    let makeComposer: () -> VoteCreateViewModel

    /// 작성 화면이 닫히면 nil이다.
    @State private var composer: VoteCreateViewModel?

    var body: some View {
        TabView(selection: self.$selectedTab) {
            Tab(value: AppTab.ledger) {
                self.tabContent { LedgerHomeView(viewModel: self.ledgerHomeViewModel) }
            } label: {
                self.tabLabel("가계부", icon: self.selectedTab == .ledger ? .walletFill : .wallet)
            }

            Tab(value: AppTab.group) {
                self
                    .tabContent {
                        GroupHomeView(viewModel: self.groupHomeViewModel) { self.composer = self.makeComposer() }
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
        .fullScreenCover(item: self.$composer) { model in
            ShouldIBuyCreateView(viewModel: model, onPublish: self.groupHomeViewModel.showPublishedPost)
                .id(model.id)
        }
        .environment(\.showToast, self.showToast)
    }

    /// 탭 내용에 탭마다 공통으로 붙는 것을 붙인다. 지금은 토스트를 그리는 자리.
    private func tabContent(@ViewBuilder _ content: () -> some View) -> some View {
        content()
            .toastStack(self.$toasts)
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
            .overlay(alignment: .bottomTrailing) {
                GlassAddButton(accessibilityLabel: "커뮤니티 글 작성", tint: Constants.communityPostButtonTint) {
                    // TODO: 커뮤니티 글 작성 화면이 생기면 여기서 띄우기
                }
                .padding([.bottom, .trailing], .s16)
            }
    }
}

// MARK: - MyPlaceholderView

// TODO: 커뮤니티 화면이 생기면 이 임시 뷰를 교체하기. 지금은 일단 여기 둔다.
private struct MyPlaceholderView: View {

    var body: some View {
        Text("마이")
    }
}

// MARK: - Constants

/// 커뮤니티 임시 화면의 버튼 색.
private enum Constants {

    // TODO: 글 작성 버튼 색이 정해지면 DS에서 가져다 쓰기. 지금은 여기에 둔다.
    static let communityPostButtonTint = Color(red: 106 / 255, green: 135 / 255, blue: 202 / 255)
}

#Preview {
    let container = DIContainer()
    container.registerAppDependencies()

    return ContentView(
        ledgerHomeViewModel: container.resolve(LedgerHomeViewModel.self),
        groupHomeViewModel: container.resolve(GroupHomeViewModel.self),
        makeComposer: { container.resolve(VoteCreateViewModel.self) }
    )
}
