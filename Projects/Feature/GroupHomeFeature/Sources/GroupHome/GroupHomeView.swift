import SwiftUI

import DesignSystem
import GroupDomain
import ShouldIBuyDomain

// MARK: - GroupHomeView

/// 그룹 홈 화면. 위에는 그룹 목록과 토글을, 아래에는 투표 중인 살까말까를 보여 준다.
public struct GroupHomeView: View {

    /// 화면의 상태와 액션. 밖에서 만들어 넣어 준다.
    private let viewModel: GroupHomeViewModel

    /// 방을 눌렀을 때 밀어 넣을 채팅방 화면. 앱이 만들어 넣는다.
    private let groupDestination: (GroupSummary) -> AnyView

    /// 방 목록에서 연 방의 식별자.
    @State private var openedGroupID: GroupSummary.ID?

    /// ViewModel을 받아 화면을 만든다.
    public init(
        viewModel: GroupHomeViewModel,
        groupDestination: @escaping (GroupSummary) -> AnyView = { _ in AnyView(EmptyView()) }
    ) {
        self.viewModel = viewModel
        self.groupDestination = groupDestination
    }

    /// 뷰 본문.
    public var body: some View {
        NavigationStack {
            self.home
                .toolbar(.hidden, for: .navigationBar)
                // 탭바는 루트가 정한다. 밀어 넣은 화면이 스스로 숨기면 뒤로 온 뒤에야 탭바가 늦게 나타난다.
                .toolbar(self.isShowingPushedScreen ? .hidden : .visible, for: .tabBar)
                .navigationDestination(item: self.detailPostID) { _ in
                    ShouldIBuyDetailView(viewModel: self.viewModel)
                }
                .navigationDestination(item: self.$openedGroupID) { groupID in
                    if let group = self.viewModel.groups.first(where: { $0.id == groupID }) {
                        self.groupDestination(group)
                    }
                }
        }
    }

    /// 상세나 채팅방을 밀어 넣었는지.
    private var isShowingPushedScreen: Bool {
        self.viewModel.detailPostID != nil || self.openedGroupID != nil
    }

    /// 상세로 연 글의 식별자 바인딩.
    private var detailPostID: Binding<ShouldIBuyPost.ID?> {
        Binding(
            get: { self.viewModel.detailPostID },
            set: { self.viewModel.detailPostID = $0 }
        )
    }

    /// 그룹 홈 본문.
    private var home: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("그룹")
                    .typography(.title3, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                    .padding(.horizontal, .s16)
                    .frame(minHeight: Constants.titleHeight)
                self.groupList
                    .padding(.top, .s8)
                    .padding(.bottom, .s16)
                self.section
                    .padding(.bottom, .s24)
            }
        }
        .scrollIndicators(.hidden)
        .safeAreaPadding(.bottom, GlassAddButton.diameter + Space.s16.rawValue)
        .background(.bgPrimary)
        .overlay(alignment: .bottomTrailing) {
            GlassAddButton(
                accessibilityLabel: "살까말까 글 작성",
                tint: Constants.writePostButtonTint,
                action: self.viewModel.startWritingPost
            )
            .padding([.bottom, .trailing], .s16)
        }
        .task {
            await self.viewModel.loadIfNeeded()
        }
    }

    /// 가로로 스크롤하는 그룹 목록.
    private var groupList: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: .s12) {
                ForEach(self.viewModel.groups) { group in
                    Button {
                        self.openedGroupID = group.id
                    } label: {
                        self.groupItem(group)
                    }
                    .buttonStyle(.dsPress)
                }
            }
            // 썸네일 위로 튀어나온 안 읽은 수 뱃지가 잘리지 않게 한다.
            .padding(.top, .s4)
        }
        .contentMargins(.horizontal, Space.s16.rawValue, for: .scrollContent)
        .scrollIndicators(.hidden)
    }

    /// 그룹 하나의 썸네일과 이름.
    private func groupItem(_ group: GroupSummary) -> some View {
        VStack(spacing: .s6) {
            RemoteImageView(url: group.thumbnailURL, placeholderIcon: .people)
                .frame(width: Constants.thumbnailSize, height: Constants.thumbnailSize)
                .clipShape(.rect(cornerRadius: Radius.r20))
                // 피그마: 항목 오른쪽 끝, 썸네일 위로 4pt 올라간 자리.
                .frame(width: Constants.groupItemWidth, alignment: .center)
                .overlay(alignment: .topTrailing) {
                    if group.unreadCount > 0 {
                        self.unreadBadge(group.unreadCount)
                            .offset(y: -4)
                    }
                }
            Text(group.name)
                .typography(.caption2, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)
                .lineLimit(1)
        }
        .frame(width: Constants.groupItemWidth)
        .accessibilityElement(children: .combine)
    }

    /// 안 읽은 메시지 수 뱃지.
    private func unreadBadge(_ count: Int) -> some View {
        Text(count, format: .number)
            .typography(.caption3, weight: .semibold)
            .foregroundStyle(.textIconPrimaryWt)
            .padding(.horizontal, .s4)
            .frame(minWidth: 16, minHeight: 16)
            .background(.brand600, in: .capsule)
            .overlay(Capsule().strokeBorder(.borderSubtle, lineWidth: 1))
            .fixedSize()
    }

    /// 제목 줄과 선택한 탭의 내용. 위에서 아래로 옅어지는 배경을 깐다.
    private var section: some View {
        VStack(spacing: 0) {
            self.sectionHeader
                .padding(.horizontal, .s20)
                .padding(.top, .s8)
                .padding(.bottom, .s12)
            self.content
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

    /// 섹션 제목. 시연 범위 밖이라 살까말까 / 소비랭킹 토글은 뺐다.
    private var sectionHeader: some View {
        HStack(spacing: .s4) {
            self.sectionTitle
                .lineLimit(1)
                .minimumScaleFactor(Constants.sectionTitleMinimumScale)
            Spacer(minLength: 0)
        }
    }

    /// 선택한 탭에 맞는 섹션 제목. 살까말까가 없으면 숫자를 붙이지 않는다.
    @ViewBuilder
    private var sectionTitle: some View {
        switch self.viewModel.selectedTab {
        case .shouldIBuy:
            HStack(spacing: .s4) {
                self.titleText("투표중인 살까말까")
                if !self.viewModel.posts.isEmpty {
                    Text(self.viewModel.posts.count, format: .number)
                        .typography(.body2, weight: .medium)
                        .foregroundStyle(.brand600)
                }
            }
            .accessibilityElement(children: .combine)
        case .spendingRanking:
            self.titleText("어제의 소비 랭킹")
        }
    }

    /// 섹션 제목 글자.
    private func titleText(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .typography(.body2, weight: .semibold)
            .foregroundStyle(.textIconPrimaryBk)
    }

    /// 살까말까 / 소비랭킹 토글.
    private var tabToggle: some View {
        SegmentedControl(
            selection: Binding(
                get: { self.viewModel.selectedTab },
                set: { self.viewModel.selectTab($0) }
            ),
            options: GroupHomeTab.allCases,
            size: .small
        ) { $0.title }
            .fixedSize()
    }

    /// 선택한 탭에 맞는 아래 영역. 소비랭킹은 아직 아무것도 보여 주지 않는다.
    @ViewBuilder
    private var content: some View {
        switch self.viewModel.selectedTab {
        case .shouldIBuy:
            ShouldIBuyCardView(viewModel: self.viewModel)
        case .spendingRanking:
            EmptyView()
        }
    }
}

// MARK: - GroupHomeView.Constants

private extension GroupHomeView {

    /// 그룹 홈 화면의 크기와 색.
    enum Constants {

        /// 상단 제목 영역의 높이.
        static let titleHeight = 54.0

        /// 그룹 항목의 너비.
        static let groupItemWidth = 64.0

        /// 그룹 썸네일의 한 변 길이.
        static let thumbnailSize = 56.0

        /// 섹션 제목이 한 줄에 들어가지 않을 때 줄일 수 있는 글자 크기 비율.
        static let sectionTitleMinimumScale = 0.7

        // TODO: 글 작성 버튼 색이 정해지면 DS에서 가져다 쓰기. 지금은 여기에 둔다.
        static let writePostButtonTint = Color(red: 216 / 255, green: 120 / 255, blue: 94 / 255)
    }
}
