import SwiftUI

import DesignSystem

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

    /// 토스트를 띄운다.
    @Environment(\.showToast) private var showToast

    /// 마이 홈을 만든다.
    public init() {}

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
                // TODO: 내 즐겨찾기와 내 카테고리 화면을 만들면 교체하기
                switch destination {
                case .favorites: PlaceholderView(menu: .favorites)
                case .categories: PlaceholderView(menu: .categories)
                }
            }
            // 이동한 화면에서 숨기면 돌아온 뒤에야 탭바가 나타나서, 이동 상태를 보고 여기서 숨긴다.
            .toolbar(self.destination == nil ? .visible : .hidden, for: .tabBar)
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

    /// 프로필 사진과 이름. 누르면 프로필 수정으로 간다.
    var profileCard: some View {
        Button(action: self.showPreparingToast) {
            HStack(spacing: .s8) {
                // TODO: 프로필을 연결하면(#101) 실제 사진과 이름으로 바꾸기
                Avatar(url: nil, size: .s48)

                Text("뭉치")
                    .typography(.body1, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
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
        case .myConcerns, .participatedConcerns, .myCommunity, .blockedUsers, .notificationSettings, .notices,
             .feedback, .terms, .appVersion, .logout, .withdrawal:
            // TODO: 화면이 생기는 메뉴부터 연결하기
            self.showPreparingToast()
        }
    }

    /// 아직 만들지 않은 기능이라고 알린다.
    func showPreparingToast() {
        self.showToast("준비 중인 기능이에요")
    }
}

// MARK: - PlaceholderView

/// 아직 내용이 없는 화면. 제목과 뒤로 가기만 있다.
private struct PlaceholderView: View {

    /// 제목으로 보일 메뉴.
    let menu: MyPageMenu

    /// 화면을 닫는다.
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Color.bgWt
            .ignoresSafeArea()
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    HStack(spacing: .s4) {
                        IconButton(.chevronLeft, accessibilityLabel: "뒤로 가기") {
                            self.dismiss()
                        }

                        Text(self.menu.title)
                            .typography(.body2, weight: .semibold)
                            .foregroundStyle(.textIconPrimaryBk)
                            .fixedSize()
                    }
                }
                .dsGlassHidden()
            }
    }
}

#Preview {
    MyPageView()
}
