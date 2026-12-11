import SwiftUI

import DesignSystem
import FeatureUtils
import ShouldIBuyDomain

// MARK: - ShouldIBuyCardView

/// 투표 중인 살까말까 카드 영역. 카드를 좌우로 넘겨 보고, 글이 없으면 빈 상태 카드를 보여 준다.
struct ShouldIBuyCardView: View {

    /// 그룹 홈의 상태와 액션.
    @Bindable var viewModel: GroupHomeViewModel

    /// 뷰 본문.
    var body: some View {
        if self.viewModel.posts.isEmpty {
            // 처음 불러오는 동안 빈 상태 카드가 깜빡이지 않게 자리만 잡아 둔다.
            Color.clear
                .frame(height: Constants.cardHeight)
        } else {
            VStack(spacing: .s16) {
                self.pager
                if self.viewModel.posts.count > 1 {
                    PageControl(pageCount: self.viewModel.posts.count, currentIndex: self.viewModel.currentPostIndex)
                }
            }
        }
    }

    /// 카드를 좌우로 넘기는 페이저. 넘긴 위치는 ViewModel의 보고 있는 글과 묶여 있어, 탭을 바꿨다 돌아와도 유지된다.
    private var pager: some View {
        TabView(selection: self.$viewModel.currentPostID) {
            ForEach(self.viewModel.posts) { post in
                self.card(post)
                    .padding(.horizontal, .s16)
                    .tag(Optional(post.id))
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(height: Constants.cardHeight)
    }

    /// 살까말까 글 하나를 보여 주는 카드. 투표 종류에 따라 이미지와 버튼이 달라진다.
    private func card(_ post: ShouldIBuyPost) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            self.header(post)
            self.productImages(post.voteType)
                .frame(height: Constants.productImageHeight)
                .padding(.top, .s16)
            self.summary(post)
                .padding(.top, .s12)
            // A/B 투표는 가격 줄이 없어 내용이 짧다. 버튼을 카드 아래에 붙여 단품 투표와 같은 자리에 둔다.
            Spacer(minLength: 0)
            self.voteButtons(post)
                .padding(.top, .s16)
        }
        .padding(.s16)
        .frame(height: Constants.cardHeight, alignment: .top)
        .background(self.cardBackground(isMine: post.isMine), in: .rect(cornerRadius: Radius.r24))
        .overlay {
            if post.isMine {
                RoundedRectangle(cornerRadius: Radius.r24.rawValue)
                    .strokeBorder(Color.brand200, lineWidth: 1.5)
            }
        }
        .contentShape(.rect(cornerRadius: Radius.r24))
        .onTapGesture {
            self.viewModel.openDetail(postID: post.id)
        }
    }

    /// 옅은 그림자가 있는 카드 바탕색.
    private var cardBackground: some ShapeStyle {
        self.cardBackground(isMine: false)
    }

    /// 카드 바탕색. 내 글은 옅은 브랜드색으로 칠한다.
    private func cardBackground(isMine: Bool) -> some ShapeStyle {
        (isMine ? Color.brand50 : Color.bgWt).shadow(.drop(
            color: GroupHomeUnlistedValue.cardShadowColor,
            radius: GroupHomeUnlistedValue.cardShadowRadius
        ))
    }

    /// 투표 종류에 맞는 상품 이미지. 단품은 1장, A/B는 가격이 붙은 2장을 나란히 놓는다.
    @ViewBuilder
    private func productImages(_ voteType: ShouldIBuyPost.VoteType) -> some View {
        switch voteType {
        case let .single(product):
            self.productImage(product, contentMode: .fit)
        case let .choice(optionA, optionB):
            HStack(alignment: .top, spacing: .s8) {
                self.choiceOption(optionA, badge: "A")
                self.choiceOption(optionB, badge: "B")
            }
        }
    }

    /// A/B 선택지 하나. 이미지 아래에 그 물건의 가격을 보여 준다.
    private func choiceOption(_ product: ShouldIBuyPost.Product, badge: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: .s8) {
            self.productImage(product, contentMode: .fill)
                .frame(height: Constants.choiceImageHeight)
                .overlay(alignment: .topLeading) {
                    self.optionBadge(badge)
                }
            self.priceText(product.price)
        }
    }

    /// 가격 한 줄.
    private func priceText(_ price: Int) -> some View {
        Text("\(AmountFormat.number(price))원")
            .typography(.body3, weight: .semibold)
            .foregroundStyle(.textIconSecondary)
            .lineLimit(1)
    }

    /// 테두리와 둥근 모서리가 있는 상품 이미지 한 장. 이미지가 없으면 가운데에 캐릭터를 보여 준다.
    @ViewBuilder
    private func productImage(_ product: ShouldIBuyPost.Product, contentMode: ContentMode) -> some View {
        let shape = RoundedRectangle(cornerRadius: GroupHomeUnlistedValue.productImageRadius)
        Group {
            if let data = product.imageData, let image = UIImage(data: data) {
                Color.bgPrimary.overlay {
                    Image(uiImage: image).resizable().aspectRatio(contentMode: contentMode)
                }
            } else if let url = product.imageURL {
                RemoteImageView(url: url, contentMode: contentMode)
            } else {
                Color.bgPrimary
                    .overlay {
                        CharacterThumbnail(size: .s112)
                    }
            }
        }
        .frame(maxWidth: .infinity)
        .clipShape(shape)
        .overlay {
            shape.strokeBorder(Color.borderSubtle, lineWidth: Constants.borderWidth)
        }
    }

    /// A/B 이미지 위에 겹치는 A · B 표시.
    private func optionBadge(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .typography(.caption1, weight: .semibold)
            .foregroundStyle(.textIconPrimaryWt)
            .frame(width: Constants.optionBadgeSize, height: Constants.optionBadgeSize)
            .background(GroupHomeUnlistedValue.optionBadgeBackground, in: .circle)
            .padding(Constants.optionBadgeInset)
            .accessibilityHidden(true)
    }

    /// 투표 버튼.
    private func voteButtons(_ post: ShouldIBuyPost) -> some View {
        ShouldIBuyVoteButtons(
            voteType: post.voteType,
            voteStatus: post.voteStatus,
            isMine: post.isMine,
            resultBackground: post.isMine ? .bgWt : .bgSecondary
        ) { choice in
            Task {
                await self.viewModel.selectVoteOption(choice, postID: post.id)
            }
        }
    }

    /// 작성자, 그룹 이름, 댓글 수.
    private func header(_ post: ShouldIBuyPost) -> some View {
        HStack(spacing: .s8) {
            RemoteImageView(url: post.author.profileImageURL, placeholderIcon: .person)
                .frame(width: Constants.avatarSize, height: Constants.avatarSize)
                .clipShape(.circle)
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: .s6) {
                    Text(post.author.nickname)
                        .typography(.body3, weight: .semibold)
                        .foregroundStyle(.textIconPrimaryBk)
                    if post.isMine {
                        Text("내 고민")
                            .typography(.caption3, weight: .semibold)
                            .foregroundStyle(.brand600)
                            .padding(.horizontal, .s6)
                            .padding(.vertical, .s2)
                            .background(.brand100, in: .rect(cornerRadius: Radius.r8))
                    }
                }
                Text(post.groupName)
                    .typography(.caption1)
                    .foregroundStyle(.textIconSecondary)
            }
            .lineLimit(1)
            Spacer(minLength: 0)
            HStack(spacing: .s2) {
                IconView(.chat, size: .s18)
                Text(self.viewModel.commentStore.count(for: post), format: .number)
                    .typography(.caption1, weight: .semibold)
            }
            .foregroundStyle(.textIconSecondary)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("댓글 \(post.commentCount)개")
        }
    }

    /// 제목, 본문, 가격. A/B 투표는 가격을 이미지 아래에 보여 주므로 여기서는 뺀다.
    private func summary(_ post: ShouldIBuyPost) -> some View {
        VStack(alignment: .leading, spacing: .s4) {
            Text(post.title)
                .typography(.body2, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
            Text(post.content)
                .typography(.caption1)
                .foregroundStyle(.textIconSecondary)
            if case let .single(product) = post.voteType {
                HStack {
                    self.priceText(product.price)
                    Spacer()
                    if let deadline = post.deadline {
                        let hours = Int(ceil(deadline.timeIntervalSinceNow / 3600))
                        Text(hours > 0 ? "\(hours)시간 남음" : "투표 마감")
                            .typography(.caption1)
                            .foregroundStyle(.textIconSecondary)
                    }
                }
                .padding(.top, .s4)
            }
        }
        .lineLimit(1)
    }

    /// 투표 중인 살까말까가 없을 때 보여 주는 티켓 모양 카드.
    private var emptyCard: some View {
        VStack(spacing: 0) {
            // 흰 배경으로 점선을 가린다.
            CharacterThumbnail(size: .s112, background: .white)
                .padding(.top, Constants.notchOffset - CharacterThumbnail.Size.s112.points / 2)
            Text("아직 올라온 살까말까가 없어요")
                .typography(.body2, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
                .padding(.top, Constants.emptyTitleTopSpacing)
            Text("고민되는 물건이 있으면 먼저 물어보세요")
                .typography(.caption1)
                .foregroundStyle(.textIconSecondary)
                .padding(.top, .s4)
            self.uploadButton
                .padding(.top, .s24)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, .s16)
        .frame(maxWidth: .infinity)
        .frame(height: Constants.cardHeight, alignment: .top)
        .background(alignment: .top) {
            self.dashedLine
        }
        .background(
            self.cardBackground,
            in: TicketShape(
                notchOffset: Constants.notchOffset,
                notchRadius: Constants.notchRadius,
                cornerRadius: Radius.r24.rawValue
            )
        )
    }

    /// 두 홈을 잇는 점선.
    private var dashedLine: some View {
        DashedDivider()
            .padding(.horizontal, .s16)
            .offset(y: Constants.notchOffset)
    }

    /// 살까말까 올리기 버튼. DS에 없는 버튼 모양이라 직접 만든다.
    private var uploadButton: some View {
        Button(action: self.viewModel.startWritingPost) {
            Text("살까말까 올리기")
                .typography(.caption1, weight: .semibold)
                .foregroundStyle(.textIconPrimaryWt)
                .padding(.horizontal, .s20)
                .padding(.vertical, .s12)
                .background(.brand500, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(.dsPress)
    }
}

// MARK: - ShouldIBuyCardView.Constants

private extension ShouldIBuyCardView {

    /// 살까말까 카드 영역에서 쓰는 수치.
    enum Constants {

        /// 카드의 높이. 살까말까 카드와 빈 상태 카드가 같다.
        static let cardHeight = 440.0

        /// 상품 이미지 영역의 높이. A/B 투표는 이미지와 가격을 합친 높이다.
        static let productImageHeight = 192.0

        /// A/B 투표에서 이미지 한 장의 높이.
        static let choiceImageHeight = 160.0

        /// 작성자 프로필 이미지의 한 변 길이.
        static let avatarSize = 36.0

        /// 상품 이미지 테두리와 빈 상태 점선의 두께.
        static let borderWidth = 1.0

        /// A/B 이미지 위 A · B 표시의 지름.
        static let optionBadgeSize = 28.0

        /// A/B 이미지의 왼쪽 위 모서리에서 A · B 표시까지의 거리. DS 간격 토큰에 없는 값이다.
        static let optionBadgeInset = 9.0

        /// 빈 상태 카드 위에서 티켓의 홈과 점선까지의 거리.
        static let notchOffset = 154.0

        /// 빈 상태 카드 티켓 홈의 반지름.
        static let notchRadius = 9.0

        /// 빈 상태 카드에서 캐릭터 아래부터 제목까지의 거리. DS 간격 토큰에 없는 값이다.
        static let emptyTitleTopSpacing = 18.0
    }
}

// MARK: - TicketShape

/// 좌우에 반원 홈이 파인 둥근 사각형.
private struct TicketShape {

    /// 위에서 홈의 중심까지의 거리.
    let notchOffset: CGFloat

    /// 홈의 반지름.
    let notchRadius: CGFloat

    /// 모서리 반지름.
    let cornerRadius: CGFloat
}

// MARK: - Shape

extension TicketShape: Shape {

    /// 주어진 영역에 맞는 티켓 모양 경로를 만든다.
    func path(in rect: CGRect) -> Path {
        let centerY = rect.minY + self.notchOffset
        var notches = Path()
        for centerX in [rect.minX, rect.maxX] {
            notches.addEllipse(in: CGRect(
                x: centerX - self.notchRadius,
                y: centerY - self.notchRadius,
                width: self.notchRadius * 2,
                height: self.notchRadius * 2
            ))
        }
        return Path(roundedRect: rect, cornerRadius: self.cornerRadius, style: .continuous)
            .subtracting(notches)
    }
}
