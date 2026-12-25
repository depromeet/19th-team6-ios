import SwiftUI

import DesignSystem
import FeatureUtils
import ShouldIBuyDomain
import UserDomain

// MARK: - ShouldIBuyPostSection

/// 상세 화면의 글 영역. 글쓴이, 제목, 본문, 상품, 투표 버튼이다. 글을 불러오기 전이면 보이지 않는다.
struct ShouldIBuyPostSection: View {

    /// 글 영역의 상태와 액션.
    let viewModel: ShouldIBuyPostViewModel

    /// 뷰 본문.
    var body: some View {
        if let summary = self.viewModel.summary {
            VStack(alignment: .leading, spacing: 0) {
                self.info(summary.shouldIBuy)
                self.productSection(summary.shouldIBuy.vote.kind)
                self.voteSection(summary)
            }
        }
    }

    // MARK: 글 내용

    /// 작성자, 제목, 본문. 본문이 없으면 제목까지만 보인다.
    private func info(_ shouldIBuy: ShouldIBuy) -> some View {
        VStack(alignment: .leading, spacing: .s16) {
            self.author(shouldIBuy.author)
            VStack(alignment: .leading, spacing: .s8) {
                Text(shouldIBuy.title)
                    .typography(.body1, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                if let content = shouldIBuy.content {
                    Text(content)
                        .typography(.body3)
                        .foregroundStyle(.textIconSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, .s16)
        .padding(.top, .s20)
        .padding(.bottom, .s24)
    }

    /// 작성자 프로필 이미지, 닉네임, 남은 시간. 마감했으면 남은 시간 자리는 비워 둔다.
    private func author(_ author: UserProfile) -> some View {
        HStack(spacing: .s12) {
            RemoteImageView(url: author.imageURL, placeholderIcon: .person)
                .frame(width: Constants.avatarSize, height: Constants.avatarSize)
                .clipShape(.circle)
            VStack(alignment: .leading, spacing: 0) {
                Text(author.nickname)
                    .typography(.body3, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                Text(self.viewModel.remainingTimeText ?? " ")
                    .typography(.caption1, weight: .medium)
                    .foregroundStyle(.textIconSecondary)
            }
            .lineLimit(1)
        }
    }

    // MARK: 상품

    /// 상품 사진, 가격, 링크. A/B 투표는 위에 상품을 고르는 탭이 있다.
    @ViewBuilder
    private func productSection(_ kind: Vote.Kind) -> some View {
        switch kind {
        case let .single(product):
            self.productContent(product)
        case let .choice(products):
            if let selected = products.first(where: { $0.id == self.viewModel.currentOption }) {
                ShouldIBuyOptionTabs(
                    selection: Binding(get: { selected.id }, set: { self.viewModel.changeCurrentOption($0) }),
                    options: zip(ShouldIBuyOptionTabs.letters, products).map {
                        .init(id: $1.id, title: $0)
                    }
                )
                .padding(.bottom, .s16)
                self.productContent(selected)
            }
        }
    }

    /// 상품 하나의 사진, 가격, 링크.
    private func productContent(_ product: Vote.Product) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            self.photos(product.imageURLs)
                .id(product.id)
            Text("\(AmountFormat.number(product.price))원")
                .typography(.title3, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
                .frame(minHeight: Constants.priceRowHeight)
                .padding(.top, .s24)
                .padding(.horizontal, .s16)
            if let linkURL = product.link {
                self.linkRow(linkURL, thumbnailURL: product.imageURLs.first)
                    .padding(.top, .s16)
                    .padding(.horizontal, .s16)
            }
        }
    }

    /// 사진을 가로로 넘겨 보는 줄. 사진이 없으면 보이지 않는다.
    @ViewBuilder
    private func photos(_ urls: [URL]) -> some View {
        if !urls.isEmpty {
            ScrollView(.horizontal) {
                HStack(spacing: .s8) {
                    ForEach(urls, id: \.self) { url in
                        RemoteImageView(url: url)
                            .frame(width: Constants.photoSize, height: Constants.photoSize)
                            .clipShape(.rect(cornerRadius: Radius.r12))
                            .overlay {
                                RoundedRectangle(cornerRadius: Radius.r12)
                                    .strokeBorder(Color.borderSubtleLight, lineWidth: Constants.borderWidth)
                            }
                    }
                }
                .padding(.horizontal, .s16)
            }
            .scrollIndicators(.hidden)
        }
    }

    /// 상품 링크 카드. 썸네일은 상품의 첫 사진이다. 누르는 동작은 아직 없다.
    private func linkRow(_ url: URL, thumbnailURL: URL?) -> some View {
        // TODO: 링크 열기(외부 앱 이동)는 방식이 정해지면 붙인다.
        HStack(spacing: .s12) {
            // TODO: 서버가 상품명과 링크 썸네일을 주면 첫 사진 대신 그것을 보여 준다.
            RemoteImageView(url: thumbnailURL)
                .frame(width: Constants.linkThumbnailSize, height: Constants.linkThumbnailSize)
                .clipShape(.rect(cornerRadius: Radius.r8))
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.r8)
                        .strokeBorder(Color.borderSubtleLight, lineWidth: Constants.borderWidth)
                }
            Text(url.linkDisplayText)
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            IconView(.externalLink, size: .s20)
                .foregroundStyle(.textIconTertiary)
        }
        .padding(.s12)
        .frame(height: Constants.linkRowHeight)
        .background(Color.bgPrimary, in: .rect(cornerRadius: .r16))
        .overlay {
            RoundedRectangle(cornerRadius: .r16)
                .strokeBorder(Color.borderSubtleLight, lineWidth: Constants.borderWidth)
        }
    }

    // MARK: 투표

    /// 투표 버튼 줄. 누르면 `ViewModel`이 투표 · 취소 · 바꿔 투표를 정한다. 내 글이면 눌리지 않는 결과를 보여 준다.
    private func voteSection(_ summary: ShouldIBuySummary) -> some View {
        Group {
            if summary.isMine {
                ShouldIBuyVoteButtons(resultOf: summary.shouldIBuy.vote, highlightsLeader: true)
            } else {
                ShouldIBuyVoteButtons(vote: summary.shouldIBuy.vote, myChoice: summary.myChoice) { choice in
                    Task {
                        await self.viewModel.selectVoteOption(choice)
                    }
                }
            }
        }
        .padding(.horizontal, .s16)
        .padding(.vertical, .s24)
    }
}

// MARK: - ShouldIBuyPostSection.Constants

/// 상세 화면 글 영역에서 쓰는 수치.
private extension ShouldIBuyPostSection {

    enum Constants {

        static let avatarSize: CGFloat = 40
        static let photoSize: CGFloat = 240
        static let priceRowHeight: CGFloat = 32
        static let linkRowHeight: CGFloat = 72
        static let linkThumbnailSize: CGFloat = 48
        static let borderWidth: CGFloat = 1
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
