import SwiftUI

import DesignSystem
import FeatureUtils
import ShouldIBuyDomain
import ShouldIBuyFeature

// MARK: - ShouldIBuyCardView

/// Figma `group_vote_card`. 살까말까 하나를 보여 주는 카드의 속 내용이다. 너비, 배경, 모서리, 그림자는 캐러셀이 씌운다.
/// 투표 종류에 따라 사진, 가격, 버튼이 달라지고, 내 글이면 버튼 자리에 눌리지 않는 득표 수를 보여 준다.
struct ShouldIBuyCardView: View {

    /// 보여 줄 살까말까.
    let summary: ShouldIBuySummary

    /// 투표 버튼을 눌렀을 때 할 일. 내 글이면 부르지 않는다.
    let onSelectVote: (Vote.Choice) -> Void

    /// 자리 표시로 가려졌는지 알려 주는 환경 값.
    @Environment(\.redactionReasons) private var redactionReasons

    /// 뷰 본문.
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            self.photoArea
            VStack(alignment: .leading, spacing: 0) {
                self.titleGroup
                self.prices
                    .padding(.top, .s8)
                // 본문이 없으면 내용이 짧다. 버튼은 카드 아래에 붙여 늘 같은 자리에 둔다.
                Spacer(minLength: 0)
                self.voteButtons
            }
            .padding(.top, .s12)
            .padding(.horizontal, .s16)
            .padding(.bottom, .s20)
        }
        .frame(height: Layout.cardHeight, alignment: .top)
    }

    // MARK: 사진

    /// 상품 사진. 위쪽을 어둡게 덮고 그 위에 작성자와 남은 시간을 겹친다. 자리 표시로 가려졌으면 어둡게 덮지 않는다.
    private var photoArea: some View {
        self.photos
            .frame(height: Layout.photoHeight)
            .overlay {
                LinearGradient(
                    colors: [.black.opacity(Layout.scrimOpacity), .clear],
                    startPoint: .top,
                    endPoint: .center
                )
                .opacity(self.redactionReasons.contains(.placeholder) ? 0 : 1)
                .allowsHitTesting(false)
            }
            .overlay(alignment: .top) {
                self.header
                    .padding(.s16)
            }
    }

    /// 투표 종류에 맞는 사진. 단품은 1장, A/B는 2장을 나란히 놓는다.
    @ViewBuilder
    private var photos: some View {
        switch self.summary.shouldIBuy.vote.kind {
        case let .single(product):
            self.photo(product)
        case let .choice(products):
            HStack(spacing: .s2) {
                ForEach(self.options(products)) { option in
                    self.photo(option.product)
                        .overlay(alignment: .bottomLeading) {
                            self.letterChip(option.letter)
                                .padding(.leading, option.isFirst ? .s16 : .s8)
                                .padding(.bottom, .s8)
                        }
                }
            }
        }
    }

    /// 상품의 첫 사진. 사진이 없으면 가운데에 캐릭터를 보여 준다.
    @ViewBuilder
    private func photo(_ product: Vote.Product) -> some View {
        if let url = product.imageURLs.first {
            RemoteImageView(url: url)
        } else {
            Color.bgSecondary
                .overlay {
                    CharacterThumbnail(size: .s80)
                }
        }
    }

    /// 사진 위에 겹치는 A, B 표시.
    private func letterChip(_ letter: String) -> some View {
        Text(letter)
            .typography(.caption2, weight: .semibold)
            .foregroundStyle(.textIconPrimaryWt)
            .frame(width: Layout.letterChipSize, height: Layout.letterChipSize)
            .background(.black.opacity(Layout.letterChipOpacity), in: .circle)
            .accessibilityHidden(true)
    }

    /// 작성자 프로필 이미지, 닉네임, 남은 시간. 마감했으면 남은 시간은 보이지 않는다.
    private var header: some View {
        let author = self.summary.shouldIBuy.author

        return HStack(spacing: .s4) {
            Avatar(url: author.imageURL, size: .s22)
                .overlay {
                    Circle().strokeBorder(.borderSubtleLight, lineWidth: Layout.borderWidth)
                }
            Text(author.nickname)
                .typography(.caption1, weight: .semibold)
            Spacer(minLength: Space.s8.rawValue)
            if let remainingTime = RemainingTimeFormat.text(until: self.summary.shouldIBuy.vote.closesAt) {
                Text(remainingTime)
                    .typography(.caption2, weight: .medium)
                    .layoutPriority(1)
            }
        }
        .lineLimit(1)
        .foregroundStyle(.textIconPrimaryWt)
    }

    // MARK: 글

    /// 제목과 본문 한 줄. 본문이 없으면 그 줄은 빠진다.
    private var titleGroup: some View {
        VStack(alignment: .leading, spacing: .s4) {
            Text(self.summary.shouldIBuy.title)
                .typography(.body3, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
            if let content = self.summary.shouldIBuy.content {
                Text(content)
                    .typography(.caption2)
                    .foregroundStyle(.textIconSecondary)
            }
        }
        .lineLimit(1)
    }

    /// 가격. A/B는 A와 B의 가격을 반씩 나눠 보여 준다.
    @ViewBuilder
    private var prices: some View {
        switch self.summary.shouldIBuy.vote.kind {
        case let .single(product):
            self.priceText(product.price)
        case let .choice(products):
            HStack(spacing: .s4) {
                ForEach(self.options(products)) { option in
                    HStack(spacing: .s4) {
                        Text(option.letter)
                            .typography(.caption1, weight: .semibold)
                            .foregroundStyle(.textIconTertiary)
                        self.priceText(option.product.price)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    /// 가격 한 줄. 예: `129000` → `129,000원`
    private func priceText(_ price: Int) -> some View {
        Text("\(AmountFormat.number(price))원")
            .typography(.caption1, weight: .semibold)
            .foregroundStyle(.textIconPrimaryBk)
            .lineLimit(1)
    }

    // MARK: 투표

    /// 투표 버튼. 내 글이면 회색 득표 수만 보여 주고, 눌러도 투표하거나 상세로 가지 않는다.
    @ViewBuilder
    private var voteButtons: some View {
        let vote = self.summary.shouldIBuy.vote
        if self.summary.isMine {
            ShouldIBuyVoteButtons(resultOf: vote, highlightsLeader: false)
                .contentShape(.rect)
                // 카드 전체에 걸린 상세 이동이 이 자리에서는 일어나지 않게 탭을 여기서 받는다.
                .onTapGesture {}
        } else {
            ShouldIBuyVoteButtons(vote: vote, myChoice: self.summary.myChoice, onSelect: self.onSelectVote)
        }
    }
}

// MARK: - ShouldIBuyCardView.Option

private extension ShouldIBuyCardView {

    /// A/B 투표의 선택지 하나.
    struct Option: Identifiable {

        /// 선택지 글자. `A` 또는 `B`다.
        let letter: String

        /// 선택지의 상품.
        let product: Vote.Product

        /// 맨 왼쪽 선택지인지.
        let isFirst: Bool

        /// 상품 ID로 구분한다.
        var id: Vote.Product.ID {
            self.product.id
        }
    }

    /// 상품마다 글자를 붙인 선택지.
    func options(_ products: [Vote.Product]) -> [Option] {
        // TODO: 상품이 셋 이상일 때의 배치가 정해지면 개수만큼 그린다. 지금은 A, B 두 개만 그린다.
        zip(["A", "B"], products).map { letter, product in
            Option(letter: letter, product: product, isFirst: product.id == products.first?.id)
        }
    }
}

// MARK: - Layout

/// 살까말까 카드의 Figma 값.
private enum Layout {

    static let cardHeight: CGFloat = 374
    static let photoHeight: CGFloat = 210
    static let letterChipSize: CGFloat = 20
    static let borderWidth: CGFloat = 1

    static let scrimOpacity: Double = 0.62
    static let letterChipOpacity: Double = 0.5
}
