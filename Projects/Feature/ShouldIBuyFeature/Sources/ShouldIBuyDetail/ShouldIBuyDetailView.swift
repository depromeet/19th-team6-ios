import SwiftUI

import DesignSystem
import FeatureUtils
import ShouldIBuyDomain

// MARK: - ShouldIBuyDetailView

/// 살까말까 글 하나의 상세 화면.
public struct ShouldIBuyDetailView: View {

    /// 화면의 상태와 액션. 밖에서 만들어 넣어 준다.
    private let viewModel: ShouldIBuyDetailViewModel

    /// 댓글 입력칸에 커서가 있는지. 글 영역을 누르면 내린다.
    @FocusState private var isCommentFocused: Bool

    /// ViewModel을 받아 화면을 만든다.
    public init(viewModel: ShouldIBuyDetailViewModel) {
        self.viewModel = viewModel
    }

    /// 뷰 본문.
    public var body: some View {
        Group {
            if let summary = self.viewModel.post.summary {
                self.loaded(summary)
            } else {
                // TODO: 서버 도입 후 첫 불러오기 실패 화면과 다시 시도 붙이기. 지금은 실패하면 빈 화면으로 남는다. (viewState 필요)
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
        .task {
            await self.viewModel.loadIfNeeded()
        }
        .refreshable {
            await self.viewModel.reload()
        }
    }

    // MARK: 불러온 뒤

    /// 글과 댓글, 아래 고정된 댓글 입력창.
    private func loaded(_ summary: ShouldIBuySummary) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                self.info(summary.shouldIBuy)
                self.productSection(summary.shouldIBuy.vote.kind)
                self.voteSection(summary)
                Color.bgSecondary
                    .frame(height: Constants.sectionDividerHeight)
                self.commentSection(summary.shouldIBuy)
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .simultaneousGesture(TapGesture().onEnded {
            self.isCommentFocused = false
        })
        .safeAreaInset(edge: .bottom, spacing: 0) {
            self.commentInputBar
        }
    }

    // MARK: 툴바

    /// 뒤로가기 버튼과 그 옆의 화면 제목. iOS 26의 리퀴드 글라스 배경은 끈다.
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        if #available(iOS 26.0, *) {
            ToolbarItem(placement: .topBarLeading) {
                self.navigationLeading
            }
            .sharedBackgroundVisibility(.hidden)
        } else {
            ToolbarItem(placement: .topBarLeading) {
                self.navigationLeading
            }
        }
    }

    /// 뒤로가기 버튼과 그 옆의 화면 제목.
    private var navigationLeading: some View {
        HStack(spacing: 0) {
            IconButton(.chevronLeft, accessibilityLabel: "뒤로") {
                self.viewModel.close()
            }
            Text(self.viewModel.post.screenTitle)
                .typography(.body3, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
                .fixedSize()
        }
    }

    // MARK: 글 내용

    /// 작성자, 제목, 본문.
    private func info(_ shouldIBuy: ShouldIBuy) -> some View {
        VStack(alignment: .leading, spacing: .s16) {
            self.author
            VStack(alignment: .leading, spacing: .s8) {
                Text(shouldIBuy.title)
                    .typography(.body1, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                Text(shouldIBuy.content)
                    .typography(.body3)
                    .foregroundStyle(.textIconSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, .s16)
        .padding(.top, .s20)
        .padding(.bottom, .s24)
    }

    /// 작성자 프로필 이미지, 닉네임, 남은 시간. 마감했으면 남은 시간 자리는 비워 둔다.
    private var author: some View {
        HStack(spacing: .s12) {
            RemoteImageView(url: self.viewModel.post.author?.imageURL, placeholderIcon: .person)
                .frame(width: Constants.avatarSize, height: Constants.avatarSize)
                .clipShape(.circle)
            VStack(alignment: .leading, spacing: 0) {
                Text(self.viewModel.post.author?.nickname ?? " ")
                    .typography(.body3, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                Text(self.viewModel.post.remainingTimeText ?? " ")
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
            if let selected = products.first(where: { $0.id == self.viewModel.post.currentOption }) {
                ShouldIBuyOptionTabs(
                    selection: Binding(get: { selected.id }, set: { self.viewModel.post.changeCurrentOption($0) }),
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
                                    .strokeBorder(Color.borderSubtle, lineWidth: Constants.borderWidth)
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
                        .strokeBorder(Color.borderSubtle, lineWidth: Constants.borderWidth)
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
        .background(Color.bgPrimary, in: .rect(cornerRadius: Constants.linkRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Constants.linkRadius)
                .strokeBorder(Color.borderSubtle, lineWidth: Constants.borderWidth)
        }
    }

    // MARK: 투표

    /// 투표 버튼 줄. 누르면 `ViewModel`이 투표 · 취소 · 바꿔 투표를 정한다.
    private func voteSection(_ summary: ShouldIBuySummary) -> some View {
        ShouldIBuyVoteButtons(vote: summary.shouldIBuy.vote, myChoice: summary.myChoice) { choice in
            Task {
                await self.viewModel.post.selectVoteOption(choice)
            }
        }
        .padding(.horizontal, .s16)
            .padding(.vertical, .s24)
    }

    // MARK: 댓글

    /// 댓글 개수와 댓글 목록.
    private func commentSection(_ shouldIBuy: ShouldIBuy) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: .s4) {
                Text("댓글")
                Text(self.viewModel.post.commentCount, format: .number)
                    .foregroundStyle(Color.brand600)
            }
            .typography(.body3, weight: .semibold)
            .foregroundStyle(.textIconPrimaryBk)
            .padding(.top, .s20)
            .padding(.bottom, .s8)
            ForEach(self.viewModel.comments.rows(for: shouldIBuy)) { row in
                ShouldIBuyCommentRowView(row: row)
            }
        }
        .padding(.horizontal, .s16)
        .padding(.bottom, .s24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 아래에 고정되는 댓글 입력창.
    private var commentInputBar: some View {
        ShouldIBuyCommentInputBar(
            text: Bindable(self.viewModel.comments).commentText,
            visibility: self.viewModel.comments.commentVisibility,
            canSend: self.viewModel.comments.canSendComment,
            isFocused: self.$isCommentFocused,
            onToggleVisibility: self.viewModel.comments.toggleCommentVisibility,
            onSend: {
                Task {
                    await self.viewModel.comments.sendComment()
                }
            }
        )
    }
}

// MARK: - Constant

/// 살까말까 상세 화면에서 쓰는 수치.
private extension ShouldIBuyDetailView {

    enum Constants {

        static let avatarSize: CGFloat = 40
        static let photoSize: CGFloat = 240
        static let priceRowHeight: CGFloat = 32
        static let linkRowHeight: CGFloat = 72
        static let linkThumbnailSize: CGFloat = 48
        /// Figma radius/16. DS `Radius`에 아직 없다.
        static let linkRadius: CGFloat = 16
        static let borderWidth: CGFloat = 1
        static let sectionDividerHeight: CGFloat = 8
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
