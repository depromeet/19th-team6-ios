import Combine
import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyDetailView

/// 살까말까 글 하나의 상세 화면. 본문은 스크롤되고, 투표 줄은 아래에 고정된다.
/// 단품 투표와 A/B 투표가 서로 다른 모양이다.
public struct ShouldIBuyDetailView: View {

    /// 화면의 상태와 액션. 밖에서 만들어 넣어 준다.
    private let viewModel: ShouldIBuyDetailViewModel

    /// 화면을 닫고 이전 화면으로 돌아가는 동작. 뒤로가기 버튼이 쓴다.
    @Environment(\.dismiss) private var dismiss

    /// ViewModel을 받아 화면을 만든다.
    public init(viewModel: ShouldIBuyDetailViewModel) {
        self.viewModel = viewModel
    }

    /// 뷰 본문.
    public var body: some View {
        Group {
            if let post = self.viewModel.post {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        self.header
                        self.media(post.voteType)
                        self.divider
                        if case let .choice(optionA, optionB) = post.voteType {
                            self.optionPrices(optionA.price, optionB.price)
                            self.divider
                        }
                        self.info(post)
                    }
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    self.bottomBar(post)
                }
            } else {
                Color.clear
            }
        }
        .background(Color.bgWt)
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: 헤더

    /// 본문 맨 위의 뒤로가기 줄. Figma `top_navigation`. 시스템 네비게이션 바 대신 본문과 함께 스크롤된다.
    private var header: some View {
        HStack(spacing: 0) {
            IconButton(.chevronLeft, accessibilityLabel: "뒤로") {
                self.dismiss()
            }
            Spacer(minLength: 0)
        }
        .padding(.leading, Constants.headerLeadingInset)
        .frame(height: Constants.headerHeight)
    }

    // MARK: 상품 이미지와 링크

    /// 투표 종류에 맞는 상품 이미지와 링크 칸. 단품은 한 장, A/B는 반반이다.
    @ViewBuilder
    private func media(_ vote: ShouldIBuyPost.VoteType) -> some View {
        switch vote {
        case let .single(product):
            RemoteImageView(url: product.imageURL, isMultiplied: true)
                .frame(height: Constants.mediaHeight)
                .overlay(alignment: .bottom) {
                    if let linkURL = product.linkURL {
                        self.linkCard(linkURL, isCompact: false)
                            .padding(.horizontal, .s16)
                            .padding(.bottom, .s16)
                    }
                }
        case let .choice(optionA, optionB):
            HStack(spacing: Constants.optionSpacing) {
                self.optionMedia(imageURL: optionA.imageURL, linkURL: optionA.linkURL, badge: "A")
                self.optionMedia(imageURL: optionB.imageURL, linkURL: optionB.linkURL, badge: "B")
            }
            .frame(height: Constants.mediaHeight)
        }
    }

    /// A/B 투표의 선택지 하나. 이미지 위에 A · B 표시와 링크 칸이 겹친다.
    private func optionMedia(imageURL: URL?, linkURL: URL?, badge: LocalizedStringKey) -> some View {
        RemoteImageView(url: imageURL)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .topLeading) {
                self.optionBadge(badge)
            }
            .overlay(alignment: .bottom) {
                if let linkURL {
                    self.linkCard(linkURL, isCompact: true)
                        .padding(.leading, .s16)
                        .padding(.trailing, .s12)
                        .padding(.bottom, .s12)
                }
            }
    }

    /// A/B 이미지 위에 겹치는 A · B 표시.
    private func optionBadge(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .typography(.caption1, weight: .semibold)
            .foregroundStyle(.textIconPrimaryWt)
            .frame(width: Constants.optionBadgeSize, height: Constants.optionBadgeSize)
            .background(Color.textIconPrimaryBk, in: .circle)
            .padding(Constants.optionBadgeInset)
            .accessibilityHidden(true)
    }

    /// 상품 링크 칸. 단품은 크게 그리고 오른쪽 화살표가 있고, A/B는 작게 그리고 화살표가 없다.
    /// 배경은 Figma의 리퀴드 글라스다. DS에 없는 모양이라 직접 만든다.
    private func linkCard(_ url: URL, isCompact: Bool) -> some View {
        Button {
            self.viewModel.linkButtonTapped(url)
        } label: {
            HStack(spacing: isCompact ? Constants.compactLinkSpacing : Constants.linkSpacing) {
                IconView(.link, size: isCompact ? .s16 : .s20)
                Text(url.linkDisplayText)
                    .typography(isCompact ? .caption1 : .body3, weight: .medium)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if !isCompact {
                    IconView(.chevronRight, size: .s20)
                        .foregroundStyle(.textIconSecondary)
                }
            }
            .foregroundStyle(.textIconPrimaryBk)
            .padding(.horizontal, isCompact ? Constants.compactLinkHorizontalPadding : Constants.linkHorizontalPadding)
            .padding(.vertical, isCompact ? Constants.compactLinkVerticalPadding : Constants.linkVerticalPadding)
            .background { self.linkCardBackground }
            .contentShape(.rect(cornerRadius: Radius.r12))
        }
        .buttonStyle(.plain)
        // DS 색이 다크 모드를 따르지 않으므로, 유리도 Figma처럼 밝게 고정한다.
        .environment(\.colorScheme, .light)
        .accessibilityLabel("상품 링크 \(url.linkDisplayText)")
    }

    /// 링크 칸 배경. iOS 26부터는 리퀴드 글라스로 뒤 이미지가 비쳐 보이고, 이전 버전은 반투명 재질로 흉내 낸다.
    @ViewBuilder
    private var linkCardBackground: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.r12)
        if #available(iOS 26.0, *) {
            Color.clear
                .glassEffect(.regular.tint(Color.bgWt.opacity(Constants.linkGlassTintOpacity)), in: shape)
        } else {
            shape.fill(.regularMaterial)
            shape.fill(Color.bgWt.opacity(Constants.linkTintOpacity))
            shape.strokeBorder(Color.borderSubtle, lineWidth: Constants.linkBorderWidth)
        }
    }

    // MARK: 글 내용

    /// 이미지 영역과 내용 영역을 가르는 얇은 선.
    private var divider: some View {
        Color.borderSubtle
            .frame(height: Constants.dividerHeight)
    }

    /// A/B 투표에서 이미지 아래에 나란히 놓는 선택지별 가격.
    private func optionPrices(_ priceA: Int, _ priceB: Int) -> some View {
        HStack(spacing: Constants.optionSpacing) {
            ForEach([priceA, priceB], id: \.self) { price in
                Text(price, format: .currency(code: "KRW"))
                    .typography(.body1, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                    .padding(.leading, .s16)
                    .padding(.trailing, .s12)
                    .padding(.vertical, .s12)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    /// 작성자, 제목, 본문과 (단품이면) 가격.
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
            if case let .single(product) = post.voteType {
                Text(product.price, format: .currency(code: "KRW"))
                    .typography(.title3, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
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

    // MARK: 아래 고정 투표 줄

    /// 아래에 고정되는 투표 줄. 투표 버튼 두 개와 댓글 버튼이 있다.
    private func bottomBar(_ post: ShouldIBuyPost) -> some View {
        HStack(spacing: .s8) {
            self.voteButtons(post.voteType)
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
            self.divider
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

    /// 투표 종류에 맞는 임시 투표 버튼 두 개. 득표 상태와 상관없이 투표 전 모양 하나이고, 누를 수 없다.
    /// 디자인 시스템 투표 버튼이 생기면 바꾼다.
    private func voteButtons(_ vote: ShouldIBuyPost.VoteType) -> some View {
        HStack(spacing: .s8) {
            switch vote {
            case .single:
                self.voteButton("사", icon: .like, minimumWidth: Constants.iconVoteButtonMinWidth)
                self.voteButton("사지마", icon: .dislike, minimumWidth: Constants.iconVoteButtonMinWidth)
            case .choice:
                self.voteButton("A", icon: nil, minimumWidth: Constants.letterVoteButtonMinWidth)
                self.voteButton("B", icon: nil, minimumWidth: Constants.letterVoteButtonMinWidth)
            }
        }
    }

    /// 투표 전 모양의 임시 투표 버튼 하나. 회색 알약이다.
    private func voteButton(_ title: LocalizedStringKey, icon: Icon?, minimumWidth: CGFloat) -> some View {
        HStack(spacing: .s4) {
            if let icon {
                IconView(icon, size: .s24)
            }
            Text(title)
        }
        .typography(.body3, weight: .semibold)
        .foregroundStyle(.textIconPrimaryBk)
        .lineLimit(1)
        .frame(minWidth: minimumWidth, maxWidth: .infinity)
        .frame(height: Constants.voteButtonHeight)
        .background(Color.bgSecondary, in: .capsule)
    }

    /// 댓글 아이콘과 댓글 수. 누를 수 있다.
    private func commentButton(_ count: Int) -> some View {
        Button(action: self.viewModel.commentButtonTapped) {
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

        /// 뒤로가기 줄의 높이. Figma `top_navigation`.
        static let headerHeight = 54.0

        /// 뒤로가기 버튼의 왼쪽 여백. Figma `button_back`의 x 위치.
        static let headerLeadingInset = 4.0

        /// 상품 이미지 영역의 높이. 단품과 A/B가 같다.
        static let mediaHeight = 360.0

        /// A/B 두 선택지 사이의 간격.
        static let optionSpacing = 2.0

        /// A/B 이미지 위 A · B 표시의 지름.
        static let optionBadgeSize = 28.0

        /// A/B 이미지의 왼쪽 위 모서리에서 A · B 표시까지의 거리. DS 간격 토큰에 없는 값이다.
        static let optionBadgeInset = 12.0

        /// 단품 링크 칸의 아이콘과 글자 사이 간격.
        static let linkSpacing = Space.s8.rawValue

        /// A/B 링크 칸의 아이콘과 글자 사이 간격.
        static let compactLinkSpacing = Space.s6.rawValue

        /// 단품 링크 칸의 좌우 안쪽 여백.
        static let linkHorizontalPadding = Space.s16.rawValue

        /// 단품 링크 칸의 위아래 안쪽 여백.
        static let linkVerticalPadding = Space.s12.rawValue

        /// A/B 링크 칸의 좌우 안쪽 여백.
        static let compactLinkHorizontalPadding = Space.s12.rawValue

        /// A/B 링크 칸의 위아래 안쪽 여백.
        static let compactLinkVerticalPadding = Space.s8.rawValue

        /// 링크 칸 재질 위에 올리는 흰색의 불투명도. Figma 유리 효과는 어두운 사진 위에서도 밝게 보여서, 60%보다 진하게 올린다.
        static let linkTintOpacity = 0.8

        /// iOS 26 유리 위에 얹는 흰색 틴트 투명도. 어두운 사진 위에서도 Figma처럼 밝게 유지한다.
        static let linkGlassTintOpacity = 0.6

        /// 링크 칸 테두리의 두께.
        static let linkBorderWidth = 0.5

        /// 영역을 가르는 선의 두께.
        static let dividerHeight = 1.0

        /// 작성자 프로필 이미지의 한 변 길이.
        static let avatarSize = 40.0

        /// 투표 버튼과 댓글 버튼의 높이.
        static let voteButtonHeight = 48.0

        /// 엄지 아이콘 투표 버튼(사 / 사지마)의 최소 너비.
        static let iconVoteButtonMinWidth = 80.0

        /// 알파벳 투표 버튼(A / B)의 최소 너비.
        static let letterVoteButtonMinWidth = 68.0

        /// 댓글 버튼의 최소 너비.
        static let commentButtonMinWidth = 80.0

        /// 투표 줄 아래 여백. Figma는 40이고, 그중 홈 인디케이터 영역 34는 안전 영역이 채운다.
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

    /// `true`면 흰 바탕과 곱하기 합성한다. 흰 배경 상품 사진이 바탕에 자연스럽게 섞이게 한다.
    var isMultiplied = false

    /// 뷰 본문.
    var body: some View {
        (self.isMultiplied ? Color.bgWt : Color.bgSecondary)
            .overlay {
                AsyncImage(url: self.url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .blendMode(self.isMultiplied ? .multiply : .normal)
                } placeholder: {
                    IconView(self.placeholderIcon, size: .s24)
                        .foregroundStyle(.textIconTertiary)
                }
            }
            .clipped()
    }
}

// MARK: - Preview

#if DEBUG

    /// 프리뷰에서 받아 둔 글을 그대로 돌려주는 stub.
    private struct PreviewObservePostUseCase: ObservePostUseCase {

        /// 돌려줄 글.
        let post: ShouldIBuyPost

        /// 받아 둔 글을 한 번 내보내는 구독을 돌려준다.
        func execute(postID: String) -> AnyPublisher<ShouldIBuyPost?, Never> {
            Just(self.post).eraseToAnyPublisher()
        }
    }

    /// 프리뷰에서 쓰는 더미 글.
    private enum PreviewPost {

        /// 단품 투표.
        static let single = ShouldIBuyPost(
            id: "preview-single",
            author: ShouldIBuyPost.Author(id: "author-서연", nickname: "서연", profileImageURL: nil),
            groupID: "group-우리의 절약방",
            groupName: "우리의 절약방",
            commentCount: 5,
            voteType: .single(ShouldIBuyPost.Product(
                imageURL: nil,
                price: 129_000,
                linkURL: URL(string: "https://shop.link/headphone-studio")
            )),
            title: "통학용 헤드폰 이거 질러도 돼?",
            content: "방학 때 알바비 모아둔 걸로 사려는데, 지금 쓰는 게 아직 멀쩡해서 고민이야.",
            voteStatus: VoteStatus(firstCount: 4, secondCount: 2)
        )

        /// A/B 투표.
        static let choice = ShouldIBuyPost(
            id: "preview-choice",
            author: ShouldIBuyPost.Author(id: "author-휘주", nickname: "휘주", profileImageURL: nil),
            groupID: "group-우리의 절약방",
            groupName: "우리의 절약방",
            commentCount: 3,
            voteType: .choice(
                optionA: ShouldIBuyPost.Product(
                    imageURL: nil,
                    price: 389_000,
                    linkURL: URL(string: "https://shop.link/headphone-white")
                ),
                optionB: ShouldIBuyPost.Product(
                    imageURL: nil,
                    price: 459_000,
                    linkURL: URL(string: "https://shop.link/headphone-black")
                )
            ),
            title: "같은 헤드폰인데 무슨 색이 나아?",
            content: "B가 7만 원 더 비싼데 그만한 값 할까?",
            voteStatus: VoteStatus(firstCount: 1, secondCount: 3)
        )
    }

    #Preview("단품") {
        NavigationStack {
            ShouldIBuyDetailView(viewModel: ShouldIBuyDetailViewModel(
                postID: PreviewPost.single.id,
                observePostUseCase: PreviewObservePostUseCase(post: PreviewPost.single)
            ))
        }
    }

    #Preview("A/B") {
        NavigationStack {
            ShouldIBuyDetailView(viewModel: ShouldIBuyDetailViewModel(
                postID: PreviewPost.choice.id,
                observePostUseCase: PreviewObservePostUseCase(post: PreviewPost.choice)
            ))
        }
    }

#endif
