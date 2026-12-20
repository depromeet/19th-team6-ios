import SwiftUI

import DesignSystem
import ShouldIBuyDomain
import ShouldIBuyFeature

// MARK: - GroupHomeView

/// 그룹 홈 화면. 투표 중인 살까말까를 보여 준다.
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
            self.scrollContent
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

    /// 그룹 홈의 내용. 제목과 살까말까 섹션을 세로로 쌓는다.
    private var scrollContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("그룹")
                    .typography(.title3, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                    .padding(.horizontal, .s16)
                    .frame(minHeight: Constants.titleHeight)
                self.section
                    .padding(.bottom, .s24)
            }
        }
        .safeAreaPadding(.bottom, GlassAddButton.diameter + Space.s16.rawValue)
        .background(.bgPrimary)
        .task {
            await self.viewModel.loadIfNeeded()
        }
        .overlay(alignment: .bottomTrailing) {
            GlassAddButton(
                accessibilityLabel: "살까말까 글 작성",
                tint: Constants.writePostButtonTint,
                action: self.viewModel.startWritingPost
            )
            .padding([.bottom, .trailing], .s16)
        }
    }

    /// 제목 줄과 살까말까 카드. 위에서 아래로 옅어지는 배경을 깐다.
    private var section: some View {
        VStack(spacing: 0) {
            self.sectionHeader
                .padding(.horizontal, .s20)
                .padding(.top, .s8)
                .padding(.bottom, .s12)
            ShouldIBuyCardView(viewModel: self.viewModel)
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

        // TODO: 글 작성 버튼 색이 정해지면 DS에서 가져다 쓰기. 지금은 여기에 둔다.
        static let writePostButtonTint = Color(red: 216 / 255, green: 120 / 255, blue: 94 / 255)
    }
}
