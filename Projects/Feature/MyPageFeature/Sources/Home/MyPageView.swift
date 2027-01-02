import SwiftUI

import DesignSystem
import UserDomain

// MARK: - MyPageView

/// 마이 탭의 홈 화면. 프로필 카드와 메뉴 묶음을 보여 주고, 누른 메뉴의 화면으로 이동한다.
/// 자기 `NavigationStack`을 가지므로 다른 스택에 push하지 않는다.
public struct MyPageView: View {

    /// 홈에서 이동할 수 있는 화면.
    private enum Destination: Hashable {

        /// 내 즐겨찾기.
        case favorites

        /// 내 카테고리.
        case categories
    }

    /// 지금 열린 화면. 홈을 보고 있으면 `nil`이다.
    @State private var destination: Destination?

    /// 로그아웃 확인을 띄웠는지.
    @State private var isShowingLogOutConfirmation = false

    /// 토스트를 띄운다.
    @Environment(\.showToast) private var showToast

    /// 마이 홈의 상태.
    private let viewModel: MyPageViewModel

    /// 내 카테고리 화면의 상태를 만든다. 화면을 열 때마다 부른다.
    private let makeCategoryListViewModel: () -> CategoryListViewModel

    /// 내 즐겨찾기 화면의 상태를 만든다. 화면을 열 때마다 부른다.
    private let makeFavoriteListViewModel: () -> FavoriteListViewModel

    /// 로그아웃을 마치면 부른다. 어느 화면으로 갈지는 앱이 정한다.
    private let onLogOut: () -> Void

    /// 마이 홈을 만든다.
    public init(
        viewModel: MyPageViewModel,
        makeCategoryListViewModel: @escaping () -> CategoryListViewModel,
        makeFavoriteListViewModel: @escaping () -> FavoriteListViewModel,
        onLogOut: @escaping () -> Void
    ) {
        self.viewModel = viewModel
        self.makeCategoryListViewModel = makeCategoryListViewModel
        self.makeFavoriteListViewModel = makeFavoriteListViewModel
        self.onLogOut = onLogOut
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: .s16) {
                    self.profileCard

                    ForEach(MyPageMenu.Section.allCases, id: \.self) { section in
                        self.sectionCard(section)
                    }
                }
                .padding(.horizontal, .s16)
                .padding(.top, .s8)
                .padding(.bottom, .s64)
            }
            .background(Color.bgSecondary.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                self.titleItem
            }
            .navigationDestination(item: self.$destination) { destination in
                switch destination {
                case .favorites: FavoriteListView(viewModel: self.makeFavoriteListViewModel())
                case .categories: CategoryListView(viewModel: self.makeCategoryListViewModel())
                }
            }
            // 이동한 화면에서 숨기면 돌아온 뒤에야 탭바가 나타나서, 이동 상태를 보고 여기서 숨긴다.
            .toolbar(self.destination == nil ? .visible : .hidden, for: .tabBar)
            .task { await self.viewModel.loadIfNeeded() }
            .dsAlert(
                isPresented: self.$isShowingLogOutConfirmation,
                title: "로그아웃할까요?",
                message: "다시 로그인하면 기록은 그대로 있어요",
                confirmTitle: "로그아웃",
                confirmVariant: .danger
            ) {
                self.logOut()
            }
        }
    }
}

// MARK: - 화면 조각

private extension MyPageView {

    /// 내비게이션 바 왼쪽의 화면 제목.
    @ToolbarContentBuilder
    var titleItem: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Text("마이")
                .typography(.body1, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
                .fixedSize()
                .accessibilityAddTraits(.isHeader)
        }
        .dsGlassHidden()
    }

    /// 프로필 사진과 이름. 누르면 프로필 수정으로 가고, 불러오지 못했으면 다시 불러온다.
    var profileCard: some View {
        Button(action: self.selectProfile) {
            HStack(spacing: .s8) {
                Avatar(url: self.viewModel.profileState?.value?.imageURL, size: .s48)

                self.profileName
                    .frame(maxWidth: .infinity, alignment: .leading)

                IconView(.chevronRight, size: .s20)
                    .foregroundStyle(.textIconTertiary)
            }
            .padding(.s16)
            .background(.bgWt, in: .rect(cornerRadius: .r20))
            .contentShape(.rect(cornerRadius: .r20))
        }
        .buttonStyle(.dsPlain)
    }

    /// 내 이름. 불러오는 동안에는 비워 두고, 실패하면 다시 누르도록 안내한다.
    @ViewBuilder
    var profileName: some View {
        switch self.viewModel.profileState {
        case let .loaded(profile):
            Text(profile.nickname)
                .typography(.body1, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
        case .failed:
            // TODO: 실패 디자인이 나오면 교체하기
            Text("불러오지 못했어요. 눌러서 다시 시도해주세요")
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconTertiary)
        case .loading, nil:
            Color.clear.frame(height: 0)
        }
    }

    /// 메뉴 묶음 하나를 담은 카드.
    func sectionCard(_ section: MyPageMenu.Section) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let title = section.title {
                Text(title)
                    .typography(.caption1, weight: .semibold)
                    .foregroundStyle(.textIconTertiary)
                    .padding(.vertical, .s12)
                    .accessibilityAddTraits(.isHeader)
            }

            ForEach(section.menus, id: \.self) { menu in
                MenuRow(
                    title: menu.title,
                    icon: menu.icon,
                    value: self.value(of: menu),
                    showsChevron: menu != .logout
                ) {
                    self.select(menu)
                }
            }
        }
        .padding(.horizontal, .s16)
        .padding(.vertical, .s8)
        .background(.bgWt, in: .rect(cornerRadius: .r20))
    }
}

// MARK: - 메뉴

private extension MyPageView {

    /// 줄 오른쪽에 보일 값. 보일 값이 없는 메뉴는 `nil`이다.
    func value(of menu: MyPageMenu) -> String? {
        switch menu {
        case .myCommunity:
            // TODO: 프로필을 연결하면(#101) 실제 커뮤니티 닉네임으로 바꾸기
            "도시락뭉치"
        case .appVersion:
            Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        case .favorites, .categories, .myConcerns, .participatedConcerns, .blockedUsers, .notificationSettings,
             .notices, .feedback, .terms, .logout, .withdrawal:
            nil
        }
    }

    /// 누른 메뉴의 화면을 연다. 아직 화면이 없는 메뉴는 준비 중이라고 알린다.
    func select(_ menu: MyPageMenu) {
        switch menu {
        case .favorites:
            self.destination = .favorites
        case .categories:
            self.destination = .categories
        case .logout:
            self.isShowingLogOutConfirmation = true
        case .myConcerns, .participatedConcerns, .myCommunity, .blockedUsers, .notificationSettings, .notices,
             .feedback, .terms, .appVersion, .withdrawal:
            // TODO: 화면이 생기는 메뉴부터 연결하기
            self.showPreparingToast()
        }
    }

    /// 확인을 닫고 로그아웃한다.
    func logOut() {
        self.isShowingLogOutConfirmation = false
        Task {
            await self.viewModel.logOut()
            self.onLogOut()
        }
    }

    /// 프로필을 불러오지 못했으면 다시 불러온다. 프로필 수정은 아직 없어 준비 중이라고 알린다.
    func selectProfile() {
        guard self.viewModel.profileState?.isFailed != true else {
            Task { await self.viewModel.loadIfNeeded() }
            return
        }

        // TODO: 프로필 수정 화면을 만들면(#101) 연결하기
        self.showPreparingToast()
    }

    /// 아직 만들지 않은 기능이라고 알린다.
    func showPreparingToast() {
        self.showToast("준비 중인 기능이에요")
    }
}
