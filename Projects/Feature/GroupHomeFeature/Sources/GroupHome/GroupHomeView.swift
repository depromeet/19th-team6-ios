import SwiftUI

import DesignSystem
import GroupDomain
import ShouldIBuyDomain

// MARK: - GroupHomeView

/// 그룹 홈 화면. 위에는 그룹 목록과 토글을, 아래에는 투표 중인 살까말까를 보여 준다.
public struct GroupHomeView: View {

    /// 화면의 상태와 액션. 밖에서 만들어 넣어 준다.
    private let viewModel: GroupHomeViewModel

    /// ViewModel을 받아 화면을 만든다.
    public init(viewModel: GroupHomeViewModel) {
        self.viewModel = viewModel
    }

    /// 뷰 본문.
    public var body: some View {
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
        .background(.bgPrimary)
        .preferredColorScheme(.light)
    }

    /// 가로로 스크롤하는 그룹 목록.
    private var groupList: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: .s12) {
                ForEach(self.viewModel.groups) { group in
                    self.groupItem(group)
                }
            }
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
            Text(group.name)
                .typography(.caption2, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)
                .lineLimit(1)
        }
        .frame(width: Constants.groupItemWidth)
        .accessibilityElement(children: .combine)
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

    /// 섹션 제목과 토글.
    private var sectionHeader: some View {
        HStack(spacing: .s4) {
            self.sectionTitle
                .lineLimit(1)
                .minimumScaleFactor(Constants.sectionTitleMinimumScale)
            Spacer(minLength: 0)
            self.tabToggle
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
                set: { self.viewModel.tabButtonTapped($0) }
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

    /// 그룹 홈 화면에서 쓰는 수치.
    enum Constants {

        /// 상단 제목 영역의 높이.
        static let titleHeight = 54.0

        /// 그룹 항목의 너비.
        static let groupItemWidth = 64.0

        /// 그룹 썸네일의 한 변 길이.
        static let thumbnailSize = 56.0

        /// 섹션 제목이 한 줄에 들어가지 않을 때 줄일 수 있는 글자 크기 비율.
        static let sectionTitleMinimumScale = 0.7
    }
}

// MARK: - RemoteImageView

/// 주소의 이미지를 불러와 주어진 자리에 보여 주는 뷰. 주소가 없거나 불러오기 전에는 기본 아이콘을 보여 준다.
struct RemoteImageView: View {

    /// 이미지 주소.
    let url: URL?

    /// 기본 아이콘.
    var placeholderIcon = Icon.image

    /// 이미지를 자리에 맞추는 방식. `.fit`이면 잘리지 않게 맞추고 배경과 곱하기 합성한다.
    var contentMode = ContentMode.fill

    /// 뷰 본문.
    var body: some View {
        Color.bgSecondary
            .overlay {
                AsyncImage(url: self.url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: self.contentMode)
                        .blendMode(self.contentMode == .fit ? .multiply : .normal)
                } placeholder: {
                    IconView(self.placeholderIcon, size: .s24)
                        .foregroundStyle(.textIconTertiary)
                }
            }
            .clipped()
    }
}
