import SwiftUI

import DesignSystem
import FeatureUtils
import ShouldIBuyDomain

// MARK: - ShouldIBuyDetailView

/// 살까말까 글 하나의 상세 화면.
public struct ShouldIBuyDetailView: View {

    /// 화면의 상태와 액션. 밖에서 만들어 넣어 준다.
    private let viewModel: ShouldIBuyDetailViewModel

    /// 이전 화면으로 돌아가는 동작.
    @Environment(\.dismiss) private var dismiss

    /// ViewModel을 받아 화면을 만든다.
    public init(viewModel: ShouldIBuyDetailViewModel) {
        self.viewModel = viewModel
    }

    /// 뷰 본문.
    public var body: some View {
        Group {
            if let displayType = self.viewModel.displayType {
                VStack(alignment: .leading, spacing: 0) {
                    self.info(displayType.post)
                        .layoutPriority(1)
                    self.productSection(displayType)
                    Spacer(minLength: 0)
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    self.bottomBar(displayType.post)
                }
            } else {
                Color.clear
            }
        }
        .background(Color.bgWt)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbar {
            self.toolbarContent
        }
        .toolbar(.hidden, for: .tabBar)
    }

    // MARK: 툴바

    /// 뒤로가기 버튼. iOS 26의 리퀴드 글라스 배경은 끈다.
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        if #available(iOS 26.0, *) {
            ToolbarItem(placement: .topBarLeading) {
                self.backButton
            }
            .sharedBackgroundVisibility(.hidden)
        } else {
            ToolbarItem(placement: .topBarLeading) {
                self.backButton
            }
        }
    }

    /// 이전 화면으로 돌아가는 버튼.
    private var backButton: some View {
        IconButton(.chevronLeft, accessibilityLabel: "뒤로") {
            self.dismiss()
        }
    }

    // MARK: 글 내용

    /// 작성자, 제목, 본문.
    private func info(_ post: ShouldIBuyPost) -> some View {
        VStack(alignment: .leading, spacing: .s16) {
            self.author(post)
            VStack(alignment: .leading, spacing: .s8) {
                Text(post.title)
                    .typography(.body1, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                Text(post.content)
                    .typography(.body3)
                    .foregroundStyle(.textIconSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, .s16)
        .padding(.top, .s20)
        .padding(.bottom, .s24)
    }

    /// 작성자 프로필 이미지, 닉네임, 그룹 이름.
    private func author(_ post: ShouldIBuyPost) -> some View {
        HStack(spacing: .s12) {
            RemoteImageView(url: post.author.profileImageURL, placeholderIcon: .person)
                .frame(width: Constants.avatarSize, height: Constants.avatarSize)
                .clipShape(.circle)
            VStack(alignment: .leading, spacing: 0) {
                Text(post.author.nickname)
                    .typography(.body3, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                Text(post.groupName)
                    .typography(.caption1, weight: .medium)
                    .foregroundStyle(.textIconSecondary)
            }
            .lineLimit(1)
        }
    }

    // MARK: 상품

    /// 상품 이미지, 가격, 링크. A/B 투표는 위에 선택 컨트롤이 있다.
    @ViewBuilder
    private func productSection(_ displayType: ShouldIBuyDetailViewModel.DisplayType) -> some View {
        switch displayType {
        case let .single(post):
            if case let .single(product) = post.voteType {
                self.mediaFrame {
                    RemoteImageView(url: product.imageURL)
                }
                self.productDetail(product)
            }
        case let .choice(post, viewingOption):
            if case let .choice(optionA, optionB) = post.voteType {
                SegmentedControl(
                    selection: Binding(get: { viewingOption }, set: { self.viewModel.selectViewingOption($0) }),
                    options: [VoteStatus.Choice.first, .second],
                    size: .large
                ) { option in
                    switch option {
                    case .first:
                        "A"
                    case .second:
                        "B"
                    }
                }
                .padding(.horizontal, .s16)
                .padding(.bottom, .s12)
                self.mediaFrame {
                    // 전환할 때 다시 불러오지 않도록 두 이미지를 겹쳐 두고 고른 것만 보인다.
                    ZStack {
                        RemoteImageView(url: optionA.imageURL)
                            .opacity(viewingOption == .first ? 1 : 0)
                        RemoteImageView(url: optionB.imageURL)
                            .opacity(viewingOption == .second ? 1 : 0)
                    }
                }
                self.productDetail(viewingOption == .first ? optionA : optionB)
            }
        }
    }

    /// 상품 이미지를 담는 둥근 테두리 칸.
    private func mediaFrame(@ViewBuilder content: () -> some View) -> some View {
        content()
            .frame(maxHeight: Constants.mediaHeight)
            .clipShape(.rect(cornerRadius: Constants.mediaCornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Constants.mediaCornerRadius)
                    .strokeBorder(Color.borderSubtle, lineWidth: Constants.borderWidth)
            }
            .padding(.horizontal, .s16)
    }

    /// 상품 가격과 링크 줄.
    private func productDetail(_ product: ShouldIBuyPost.Product) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("\(AmountFormat.number(product.price))원")
                .typography(.title3, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
                .frame(minHeight: Constants.priceRowHeight)
            if let linkURL = product.linkURL {
                self.linkRow(linkURL)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, .s16)
        .padding(.top, .s4)
    }

    /// 상품 링크 줄.
    private func linkRow(_ url: URL) -> some View {
        Button {
            self.viewModel.openProductLink(url)
        } label: {
            HStack(spacing: .s8) {
                IconView(.link, size: .s20)
                    .foregroundStyle(.textIconTertiary)
                Text(url.linkDisplayText)
                    .typography(.body3, weight: .medium)
                    .foregroundStyle(.textIconSecondary)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                IconView(.chevronRight, size: .s20)
                    .foregroundStyle(.textIconTertiary)
            }
            .padding(.horizontal, .s16)
            .padding(.vertical, .s12)
            .overlay {
                RoundedRectangle(cornerRadius: Radius.r12)
                    .strokeBorder(Color.borderSubtle, lineWidth: Constants.borderWidth)
            }
            .contentShape(.rect(cornerRadius: Radius.r12))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("상품 링크 \(url.linkDisplayText)")
    }

    // MARK: 아래 고정 투표 줄

    /// 아래에 고정되는 투표 줄. 투표 버튼 두 개와 댓글 버튼이 있다.
    private func bottomBar(_ post: ShouldIBuyPost) -> some View {
        HStack(spacing: .s8) {
            self.voteButtons(post)
            self.commentButton(post.commentCount)
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s24)
        .padding(.bottom, Constants.bottomBarBottomPadding)
        .background {
            self.bottomBarBackground
                .ignoresSafeArea(edges: .bottom)
        }
        .overlay(alignment: .top) {
            Color.borderSubtle
                .frame(height: Constants.dividerHeight)
        }
    }

    /// 투표 줄 뒤의 배경. 위쪽은 투명하고 아래로 갈수록 흰색이다. DS에 없는 값이라 직접 만든다.
    private var bottomBarBackground: some View {
        LinearGradient(
            stops: [
                .init(color: Color.bgWt.opacity(0), location: 0),
                .init(color: Color.bgWt, location: Constants.bottomBarGradientStop),
                .init(color: Color.bgWt, location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    /// 투표 종류에 맞는 투표 버튼 두 개. 누르면 `ViewModel`이 투표 · 취소 · 바꿔 투표를 정한다.
    /// 댓글 버튼 자리를 뺀 나머지 너비를 쓴다.
    private func voteButtons(_ post: ShouldIBuyPost) -> some View {
        VoteButtonGroup(
            kind: VoteButtonGroup.Kind(post.voteType),
            leftCount: post.voteStatus.firstCount,
            rightCount: post.voteStatus.secondCount,
            selection: post.voteStatus.myChoice.map(VoteButtonGroup.Side.init)
        ) { side in
            Task {
                await self.viewModel.selectVoteOption(VoteStatus.Choice(side))
            }
        }
    }

    /// 댓글 아이콘과 댓글 수. 누를 수 있다.
    private func commentButton(_ count: Int) -> some View {
        Button(action: self.viewModel.showComments) {
            HStack(spacing: .s4) {
                IconView(.chat, size: .s24)
                Text(count, format: .number)
            }
            .typography(.body3, weight: .semibold)
            .foregroundStyle(.textIconPrimaryBk)
            .padding(.horizontal, .s16)
            .frame(minWidth: Constants.commentButtonMinWidth)
            .frame(height: Constants.voteButtonHeight)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("댓글 \(count)개")
    }
}

// MARK: - ShouldIBuyDetailView.Constants

private extension ShouldIBuyDetailView {

    /// 살까말까 상세 화면에서 쓰는 수치.
    enum Constants {

        /// 작성자 프로필 이미지의 한 변 길이.
        static let avatarSize = 40.0

        /// 상품 이미지 칸의 최대 높이. 화면이 작으면 줄어든다.
        static let mediaHeight = 272.0

        /// 상품 이미지 칸의 모서리 반경. DS에 없는 값이다.
        static let mediaCornerRadius = 16.0

        /// 가격 줄의 높이.
        static let priceRowHeight = 56.0

        /// 이미지 칸과 링크 줄 테두리의 두께.
        static let borderWidth = 1.0

        /// 구분선의 두께.
        static let dividerHeight = 1.0

        /// 투표 버튼과 댓글 버튼의 높이.
        static let voteButtonHeight = 48.0

        /// 댓글 버튼의 최소 너비.
        static let commentButtonMinWidth = 80.0

        /// 투표 줄 아래 여백. Figma 40 중 34는 안전 영역이 채운다.
        static let bottomBarBottomPadding = 6.0

        /// 투표 줄 배경이 완전한 흰색이 되는 위치(0~1).
        static let bottomBarGradientStop = 0.35
    }
}

// MARK: - URL

private extension URL {

    /// 링크 칸에 보여 줄 글. 주소에서 scheme을 뺀 host와 경로다.
    var linkDisplayText: String {
        guard let host = self.host() else { return self.absoluteString }
        let path = self.path()
        return path == "/" ? host : "\(host)\(path)"
    }
}

// MARK: - RemoteImageView

/// 주소의 이미지를 불러와 주어진 자리에 보여 주는 뷰. 주소가 없거나 불러오기 전에는 기본 아이콘을 보여 준다.
/// 그룹 홈에도 같은 뷰가 따로 있다. 공용 위치가 생기면 합친다.
private struct RemoteImageView: View {

    /// 이미지 주소.
    let url: URL?

    /// 기본 아이콘.
    var placeholderIcon = Icon.image

    /// 뷰 본문.
    var body: some View {
        Color.bgSecondary
            .overlay {
                AsyncImage(url: self.url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    IconView(self.placeholderIcon, size: .s24)
                        .foregroundStyle(.textIconTertiary)
                }
                // 채우면서 넘친 부분이 주변 버튼의 탭을 가로채지 않게 한다.
                .allowsHitTesting(false)
            }
            .clipped()
    }
}
