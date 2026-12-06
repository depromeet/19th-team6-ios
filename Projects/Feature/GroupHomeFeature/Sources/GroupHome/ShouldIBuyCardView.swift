import SwiftUI

import DesignSystem
import ShouldIBuyDomain

// MARK: - ShouldIBuyCardView

/// 투표 중인 살까말까 카드 영역. 카드를 좌우로 넘겨 보고, 글이 없으면 빈 상태 카드를 보여 준다.
struct ShouldIBuyCardView: View {

    /// 그룹 홈의 상태와 액션.
    @Bindable var viewModel: GroupHomeViewModel

    /// 뷰 본문.
    var body: some View {
        if self.viewModel.posts.isEmpty {
            self.emptyCard
                .padding(.horizontal, .s16)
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
            self.productImages(post.vote)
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
        .background(self.cardBackground, in: .rect(cornerRadius: Radius.r24))
    }

    /// 옅은 그림자가 있는 카드 바탕색.
    private var cardBackground: some ShapeStyle {
        Color.bgWt.shadow(.drop(
            color: GroupHomeUnlistedValue.cardShadowColor,
            radius: GroupHomeUnlistedValue.cardShadowRadius
        ))
    }

    /// 투표 종류에 맞는 상품 이미지. 단품은 1장, A/B는 가격이 붙은 2장을 나란히 놓는다.
    @ViewBuilder
    private func productImages(_ vote: ShouldIBuyPost.Vote) -> some View {
        switch vote {
        case let .single(product):
            self.productImage(url: product.imageURL, contentMode: .fit)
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
            self.productImage(url: product.imageURL, contentMode: .fill)
                .frame(height: Constants.choiceImageHeight)
                .overlay(alignment: .topLeading) {
                    self.optionBadge(badge)
                }
            self.priceText(product.price)
        }
    }

    /// 가격 한 줄.
    private func priceText(_ price: Int) -> some View {
        // 통화 포맷은 한국어 환경에서 "₩129,000"이 되어, 숫자만 포맷하고 "원"을 붙인 통문장으로 쓴다.
        Text("\(price.formatted())원")
            .typography(.body3, weight: .semibold)
            .foregroundStyle(.textIconSecondary)
            .lineLimit(1)
    }

    /// 테두리와 둥근 모서리가 있는 상품 이미지 한 장. 이미지가 없으면 가운데에 캐릭터를 보여 준다.
    @ViewBuilder
    private func productImage(url: URL?, contentMode: ContentMode) -> some View {
        let shape = RoundedRectangle(cornerRadius: GroupHomeUnlistedValue.productImageRadius)
        Group {
            if let url {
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

    /// 투표 종류에 맞는 투표 버튼 두 개. 투표 후에는 득표 비율대로 너비를 나눈다.
    private func voteButtons(_ post: ShouldIBuyPost) -> some View {
        let options = self.voteOptions(post.vote)
        let minimumWidth = options.left.icon == nil ? Constants.letterVoteButtonMinWidth : Constants
            .iconVoteButtonMinWidth
        return GeometryReader { proxy in
            let widths = self.voteButtonWidths(post.tally, minimumWidth: minimumWidth, totalWidth: proxy.size.width)
            HStack(spacing: .s8) {
                self.voteButton(options.left, choice: .left, post: post, width: widths.left)
                self.voteButton(options.right, choice: .right, post: post, width: widths.right)
            }
        }
        .frame(height: Constants.voteButtonHeight)
        // 투표 · 취소 · 바꿔 투표의 응답으로 득표 정보가 바뀌면 너비와 모양을 애니메이션한다.
        .animation(.spring(duration: Constants.voteAnimationDuration, bounce: 0), value: post.tally)
    }

    /// 투표 종류에 맞는 왼쪽 · 오른쪽 버튼의 글자와 아이콘.
    private func voteOptions(_ vote: ShouldIBuyPost.Vote) -> (left: VoteOption, right: VoteOption) {
        switch vote {
        case .single:
            (VoteOption(title: "사", icon: .like), VoteOption(title: "사지마", icon: .dislike))
        case .choice:
            (VoteOption(title: "A", icon: nil), VoteOption(title: "B", icon: nil))
        }
    }

    /// 두 버튼의 너비. 투표 전에는 반씩, 투표 후에는 득표 비율대로 나누되 최소 너비보다 좁아지지 않게 한다.
    private func voteButtonWidths(
        _ tally: VoteTally,
        minimumWidth: CGFloat,
        totalWidth: CGFloat
    ) -> (left: CGFloat, right: CGFloat) {
        let availableWidth = max(totalWidth - Space.s8.rawValue, 0)
        let totalCount = tally.leftCount + tally.rightCount
        guard tally.myChoice != nil, totalCount > 0 else {
            return (availableWidth / 2, availableWidth / 2)
        }
        let ratioWidth = availableWidth * CGFloat(tally.leftCount) / CGFloat(totalCount)
        let maximumWidth = max(availableWidth - minimumWidth, minimumWidth)
        let leftWidth = min(max(ratioWidth, minimumWidth), maximumWidth)
        return (leftWidth, availableWidth - leftWidth)
    }

    /// 작성자, 그룹 이름, 댓글 수.
    private func header(_ post: ShouldIBuyPost) -> some View {
        HStack(spacing: .s8) {
            RemoteImageView(url: post.author.profileImageURL, placeholderIcon: .person)
                .frame(width: Constants.avatarSize, height: Constants.avatarSize)
                .clipShape(.circle)
            VStack(alignment: .leading, spacing: 0) {
                Text(post.author.nickname)
                    .typography(.body3, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                Text(post.groupName)
                    .typography(.caption1)
                    .foregroundStyle(.textIconSecondary)
            }
            .lineLimit(1)
            Spacer(minLength: 0)
            HStack(spacing: .s2) {
                IconView(.chat, size: .s18)
                Text(post.commentCount, format: .number)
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
            if case let .single(product) = post.vote {
                self.priceText(product.price)
                    .padding(.top, .s4)
            }
        }
        .lineLimit(1)
    }

    /// 투표 버튼 하나. 누르면 투표하거나 취소하고, 너비와 모양이 애니메이션으로 바뀐다.
    /// DS에 없는 버튼 모양이라 직접 만든다.
    private func voteButton(
        _ option: VoteOption,
        choice: VoteTally.Choice,
        post: ShouldIBuyPost,
        width: CGFloat
    ) -> some View {
        let state = VoteButtonState(tally: post.tally, choice: choice)
        let count = choice == .left ? post.tally.leftCount : post.tally.rightCount
        return Button {
            Task {
                await self.viewModel.voteButtonTapped(choice, postID: post.id)
            }
        } label: {
            HStack(spacing: .s4) {
                if let icon = option.icon {
                    IconView(icon, size: .s24)
                }
                // 안 고른 엄지 버튼은 글자를 숨기고 아이콘과 득표 수만 보여 준다.
                if state != .notChosen || option.icon == nil {
                    Text(option.title)
                }
                if state != .beforeVote {
                    Text(count, format: .number)
                }
            }
            .typography(.body3, weight: .semibold)
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(self.voteButtonForeground(state))
            .frame(width: width, height: Constants.voteButtonHeight)
            .background(self.voteButtonBackground(state, choice: choice), in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(state == .beforeVote ? Text(option.title) : Text("\(option.title) \(count)표"))
        .accessibilityAddTraits(state == .chosen ? .isSelected : [])
    }

    /// 투표 버튼의 글자 · 아이콘 색.
    private func voteButtonForeground(_ state: VoteButtonState) -> Color {
        switch state {
        case .beforeVote:
            .textIconPrimaryBk
        case .chosen:
            .textIconPrimaryWt
        case .notChosen:
            .textIconSecondary
        }
    }

    /// 투표 버튼의 배경색. 내가 고른 버튼은 왼쪽이 초록, 오른쪽이 빨강이다.
    private func voteButtonBackground(_ state: VoteButtonState, choice: VoteTally.Choice) -> Color {
        switch (state, choice) {
        case (.chosen, .left):
            .brand500
        case (.chosen, .right):
            GroupHomeUnlistedValue.voteRightChosenBackground
        case (.beforeVote, _), (.notChosen, _):
            .bgSecondary
        }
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
        HorizontalLine()
            .stroke(
                Color.borderDefault,
                style: StrokeStyle(lineWidth: Constants.borderWidth, dash: Constants.dashPattern)
            )
            .frame(height: Constants.borderWidth)
            .padding(.horizontal, .s16)
            .offset(y: Constants.notchOffset)
    }

    /// 살까말까 올리기 버튼. DS에 없는 버튼 모양이라 직접 만든다.
    private var uploadButton: some View {
        Button(action: self.viewModel.uploadButtonTapped) {
            Text("살까말까 올리기")
                .typography(.caption1, weight: .semibold)
                .foregroundStyle(.textIconPrimaryWt)
                .padding(.horizontal, .s20)
                .padding(.vertical, .s12)
                .background(.brand500, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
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

        /// 투표 버튼의 높이.
        static let voteButtonHeight = 48.0

        /// 엄지 아이콘 투표 버튼(사 / 사지마)의 최소 너비.
        static let iconVoteButtonMinWidth = 80.0

        /// 알파벳 투표 버튼(A / B)의 최소 너비.
        static let letterVoteButtonMinWidth = 68.0

        /// 득표 정보가 바뀔 때 버튼이 바뀌는 애니메이션 시간(초).
        static let voteAnimationDuration = 0.25

        /// A/B 이미지 위 A · B 표시의 지름.
        static let optionBadgeSize = 28.0

        /// A/B 이미지의 왼쪽 위 모서리에서 A · B 표시까지의 거리. DS 간격 토큰에 없는 값이다.
        static let optionBadgeInset = 9.0

        /// 빈 상태 카드 위에서 티켓의 홈과 점선까지의 거리.
        static let notchOffset = 154.0

        /// 빈 상태 카드 티켓 홈의 반지름.
        static let notchRadius = 9.0

        /// 빈 상태 점선의 선 길이와 빈칸 길이.
        static let dashPattern: [CGFloat] = [6, 4]

        /// 빈 상태 카드에서 캐릭터 아래부터 제목까지의 거리. DS 간격 토큰에 없는 값이다.
        static let emptyTitleTopSpacing = 18.0
    }
}

// MARK: - VoteOption

/// 투표 버튼 하나에 보여 줄 글자와 아이콘.
private struct VoteOption {

    /// 버튼 글자. 사, 사지마, A, B.
    let title: String

    /// 버튼 아이콘. A / B 버튼은 없다.
    let icon: Icon?
}

// MARK: - VoteButtonState

/// 투표 버튼 하나의 모양을 정하는 상태.
private enum VoteButtonState {

    /// 아직 투표하지 않음.
    case beforeVote

    /// 내가 고른 버튼.
    case chosen

    /// 투표했지만 내가 고르지 않은 버튼.
    case notChosen

    /// 득표 정보와 버튼의 선택지로 상태를 정한다.
    init(tally: VoteTally, choice: VoteTally.Choice) {
        if let myChoice = tally.myChoice {
            self = myChoice == choice ? .chosen : .notChosen
        } else {
            self = .beforeVote
        }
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

// MARK: - HorizontalLine

/// 영역의 가운데를 가로지르는 선.
private struct HorizontalLine {}

// MARK: - Shape

extension HorizontalLine: Shape {

    /// 왼쪽 끝에서 오른쪽 끝까지의 경로를 만든다.
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}
