import SwiftUI
import UIKit

import DesignSystem
import FeatureUtils
import ShouldIBuyDomain

// MARK: - ShouldIBuyDetailView

/// 살까말까 상세. 투표와 댓글 수는 그룹 홈과 같은 상태를 쓴다.
struct ShouldIBuyDetailView: View {

    @Bindable var viewModel: GroupHomeViewModel

    /// A/B에서 지금 보는 쪽.
    @State private var currentOption = VoteStatus.Choice.first

    /// 댓글 시트를 열었는지.
    @State private var isShowingComments = false

    /// 댓글 시트의 높이 단계.
    @State private var commentDetent = PresentationDetent.medium

    /// 댓글 입력 중 시트를 중간 높이로 고정할지.
    @State private var isCommentLockedToMedium = false

    /// 내 글 더보기 시트를 열었는지.
    @State private var isShowingMoreSheet = false

    /// 더보기 시트가 닫힌 뒤 마감 확인 팝업을 띄울지.
    @State private var willAskCloseVoting = false

    /// 투표 마감 확인 팝업을 띄웠는지.
    @State private var isShowingCloseVotingPopup = false

    /// 결정 선택 시트를 열었는지.
    @State private var isShowingDecisionSheet = false

    /// 결정 선택 시트가 닫힌 뒤 마감할지.
    @State private var willCloseVoting = false

    var body: some View {
        Group {
            if let post = self.viewModel.detailPost {
                self.content(post)
            } else {
                Color.bgWt
            }
        }
        .background(.bgWt)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)
        .toolbar(.hidden, for: .tabBar)
        // 시스템 뒤로 버튼은 리퀴드 글래스 배경을 끌 수 없어 직접 그린다. 밀어서 뒤로 가기는 아래 UINavigationController 확장이 살린다.
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    self.viewModel.detailPostID = nil
                } label: {
                    IconView(.chevronLeft, size: .s24)
                        .foregroundStyle(.textIconPrimaryBk)
                }
            }
            .plainToolbarBackground()
            if self.viewModel.detailPost != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        self.isShowingMoreSheet = true
                    } label: {
                        IconView(.more, size: .s24)
                            .foregroundStyle(.textIconPrimaryBk)
                    }
                }
                .plainToolbarBackground()
            }
        }
        .dsToast(self.$viewModel.detailToastMessage, bottomPadding: 96)
        .sheet(isPresented: self.$isShowingMoreSheet, onDismiss: {
            // 시트가 다 내려간 뒤에 팝업을 띄워야 팝업이 씹히지 않는다.
            if self.willAskCloseVoting {
                self.willAskCloseVoting = false
                // 팝업은 아래에서 올라오지 않고 제자리에서 나타나게 한다.
                var transaction = Transaction()
                transaction.disablesAnimations = true
                withTransaction(transaction) {
                    self.isShowingCloseVotingPopup = true
                }
            }
        }) {
            ShouldIBuyMoreSheet(
                editDidTap: {
                    self.isShowingMoreSheet = false
                    self.viewModel.showComingSoon()
                },
                closeVotingDidTap: {
                    self.willAskCloseVoting = true
                    self.isShowingMoreSheet = false
                },
                deleteDidTap: {
                    self.isShowingMoreSheet = false
                    self.viewModel.showComingSoon()
                },
                closeDidTap: {
                    self.isShowingMoreSheet = false
                }
            )
            .presentationDetents([.height(ShouldIBuyMoreSheet.height)])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(Radius.r24.rawValue)
        }
        .fullScreenCover(isPresented: self.$isShowingCloseVotingPopup) {
            ShouldIBuyCloseVotingPopup(
                cancelDidTap: {
                    self.dismissPopupWithoutAnimation()
                },
                confirmDidTap: {
                    self.dismissPopupWithoutAnimation()
                    self.isShowingDecisionSheet = true
                }
            )
            .presentationBackground(.clear)
        }
        .sheet(isPresented: self.$isShowingDecisionSheet, onDismiss: {
            // 시트가 다 내려간 뒤에 상세를 닫는다.
            guard self.willCloseVoting else { return }
            self.willCloseVoting = false
            Task {
                await self.viewModel.closeVotingOfDetailPost()
            }
        }) {
            if let post = self.viewModel.detailPost {
                ShouldIBuyDecisionSheet(
                    post: post,
                    closeDidTap: {
                        self.isShowingDecisionSheet = false
                    },
                    submitDidTap: {
                        self.willCloseVoting = true
                        self.isShowingDecisionSheet = false
                    }
                )
                .presentationDetents([.height(ShouldIBuyDecisionSheet.height(for: post))])
                .presentationCornerRadius(Radius.r24.rawValue)
            }
        }
        .sheet(isPresented: self.$isShowingComments) {
            if let post = self.viewModel.detailPost {
                ShouldIBuyCommentSheet(
                    viewModel: self.viewModel,
                    post: post,
                    detent: self.$commentDetent,
                    isLockedToMedium: self.$isCommentLockedToMedium
                )
                .presentationDetents(
                    self.isCommentLockedToMedium ? [.medium] : [.medium, .large],
                    selection: self.$commentDetent
                )
                .presentationDragIndicator(.visible)
                // 목록을 끌면 시트가 커지지 않고 스크롤한다. 크기는 위쪽(손잡이·제목)을 끌어 바꾼다.
                .presentationContentInteraction(.scrolls)
                .presentationCornerRadius(Radius.r24.rawValue)
            }
        }
    }

    /// 마감 팝업을 애니메이션 없이 닫는다.
    private func dismissPopupWithoutAnimation() {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            self.isShowingCloseVotingPopup = false
        }
    }

    private func content(_ post: ShouldIBuyPost) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                self.header(post)
                    .padding(.top, .s12)
                Text(post.title)
                    .typography(.body2, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                    .padding(.top, .s20)
                if !post.content.isEmpty {
                    Text(post.content)
                        .typography(.caption1)
                        .foregroundStyle(.textIconSecondary)
                        .padding(.top, .s8)
                }
                self.productSection(post.voteType)
                    .padding(.top, .s20)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, .s16)
            .padding(.bottom, .s24)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            self.bottomBar(post)
        }
    }

    private func header(_ post: ShouldIBuyPost) -> some View {
        HStack(spacing: .s12) {
            RemoteImageView(url: post.author.profileImageURL, placeholderIcon: .person)
                .frame(width: Constants.avatarSize, height: Constants.avatarSize)
                .clipShape(.circle)
            VStack(alignment: .leading, spacing: .s2) {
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
                            .background(.brand50, in: .rect(cornerRadius: Radius.r8))
                    }
                }
                Text(post.groupName)
                    .typography(.caption1)
                    .foregroundStyle(.textIconSecondary)
            }
            .lineLimit(1)
            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private func productSection(_ voteType: ShouldIBuyPost.VoteType) -> some View {
        switch voteType {
        case let .single(product):
            self.product(product, contentMode: .fill)
        case let .choice(optionA, optionB):
            VStack(alignment: .leading, spacing: .s16) {
                SegmentedControl(
                    selection: self.$currentOption,
                    options: [VoteStatus.Choice.first, .second],
                    size: .large
                ) { $0 == .first ? "A" : "B" }
                self.product(self.currentOption == .first ? optionA : optionB, contentMode: .fill)
                    .id(self.currentOption == .first ? "A" : "B")
            }
        }
    }

    private func product(_ product: ShouldIBuyPost.Product, contentMode: ContentMode) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            self.productImage(product, contentMode: contentMode)
                .frame(height: Constants.imageHeight)
            Text("\(AmountFormat.number(product.price))원")
                .typography(.title3, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
                .frame(minHeight: Constants.priceHeight)
            if let link = product.link, let url = ShouldIBuyPost.Product.webURL(for: link) {
                self.linkBox(link, destination: url)
            }
        }
    }

    private func productImage(_ product: ShouldIBuyPost.Product, contentMode: ContentMode) -> some View {
        let shape = RoundedRectangle(cornerRadius: GroupHomeUnlistedValue.productImageRadius)
        return Group {
            if let data = product.imageData, let image = UIImage(data: data) {
                Color.bgPrimary.overlay {
                    Image(uiImage: image).resizable().scaledToFit()
                }
            } else if let url = product.imageURL {
                // 사진 영역 크기는 고정하고, 사진은 잘리지 않게 맞춘다. 남는 여백은 사진 가장자리 색으로 채운다.
                FittedProductImage(url: url)
            } else {
                Color.bgPrimary
                    .overlay {
                        CharacterThumbnail(size: .s112)
                    }
            }
        }
        .frame(maxWidth: .infinity)
        .clipShape(shape)
        // .fill 이미지가 프레임 밖으로 넘친 영역이 A/B 토글 터치를 가로채지 않게 한다.
        .allowsHitTesting(false)
        .contentShape(shape)
        .overlay {
            shape.strokeBorder(Color.borderSubtle, lineWidth: 1)
        }
    }

    private func linkBox(_ link: String, destination: URL) -> some View {
        Link(destination: destination) {
            HStack(spacing: .s8) {
                IconView(.link, size: .s20)
                    .foregroundStyle(.textIconTertiary)
                Text(link)
                    .typography(.caption1)
                    .foregroundStyle(.textIconPrimaryBk)
                    .lineLimit(1)
                Spacer(minLength: 0)
                IconView(.chevronRight, size: .s16)
                    .foregroundStyle(.textIconTertiary)
            }
            .padding(.vertical, .s12)
            .padding(.horizontal, .s16)
            .overlay {
                RoundedRectangle(cornerRadius: Radius.r12.rawValue)
                    .strokeBorder(Color.borderSubtle, lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }

    private func bottomBar(_ post: ShouldIBuyPost) -> some View {
        HStack(spacing: .s12) {
            ShouldIBuyVoteButtons(voteType: post.voteType, voteStatus: post.voteStatus, isMine: post.isMine) { choice in
                Task {
                    await self.viewModel.selectVoteOption(choice, postID: post.id)
                }
            }
            Button {
                self.commentDetent = .medium
                self.isCommentLockedToMedium = false
                self.isShowingComments = true
            } label: {
                HStack(spacing: .s4) {
                    IconView(.chat, size: .s24)
                    Text(self.viewModel.commentStore.count(for: post), format: .number)
                        .typography(.body3, weight: .semibold)
                }
                .foregroundStyle(.textIconPrimaryBk)
                .frame(minWidth: Constants.commentButtonMinWidth, minHeight: Constants.commentButtonMinHeight)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s12)
        .padding(.bottom, .s8)
        .background(.bgWt)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.borderSubtle)
                .frame(height: 1)
        }
    }
}

// MARK: - ShouldIBuyDetailView.Constants

private extension ShouldIBuyDetailView {

    enum Constants {

        static let avatarSize = 40.0

        static let imageHeight = 272.0

        static let priceHeight = 56.0

        static let commentButtonMinWidth = 56.0

        static let commentButtonMinHeight = 48.0
    }
}

// MARK: - FittedProductImage

/// 잘리지 않게 맞춘 상품 사진. 남는 여백은 사진 왼쪽 위 모서리 색으로 채워 사진 배경과 이어 보이게 한다.
struct FittedProductImage: View {

    let url: URL

    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Color(uiColor: Self.cornerColor(of: image) ?? .white)
                    .overlay {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                    }
            } else {
                Color.bgSecondary
            }
        }
        .task(id: self.url) {
            self.image = await Self.load(self.url)
        }
    }

    private static func load(_ url: URL) async -> UIImage? {
        if url.isFileURL {
            return UIImage(contentsOfFile: url.path)
        }
        guard let (data, _) = try? await URLSession.shared.data(from: url) else { return nil }
        return UIImage(data: data)
    }

    /// 사진 왼쪽 위 2×2 픽셀의 평균 색.
    private static func cornerColor(of image: UIImage) -> UIColor? {
        guard let cgImage = image.cgImage?.cropping(to: CGRect(x: 0, y: 0, width: 2, height: 2)) else { return nil }
        var pixel = [UInt8](repeating: 0, count: 4)
        guard let context = CGContext(
            data: &pixel,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        return UIColor(
            red: CGFloat(pixel[0]) / 255,
            green: CGFloat(pixel[1]) / 255,
            blue: CGFloat(pixel[2]) / 255,
            alpha: 1
        )
    }
}

// MARK: - 툴바 리퀴드 글래스 끄기

private extension ToolbarContent {

    /// iOS 26의 툴바 버튼 리퀴드 글래스 배경을 끈다. 그 전 버전은 그대로 둔다.
    @ToolbarContentBuilder
    func plainToolbarBackground() -> some ToolbarContent {
        if #available(iOS 26.0, *) {
            self.sharedBackgroundVisibility(.hidden)
        } else {
            self
        }
    }
}

// MARK: - UINavigationController + @retroactive UIGestureRecognizerDelegate

/// 뒤로 버튼을 숨겨도 화면 왼쪽 끝을 밀어 뒤로 갈 수 있게 한다.
extension UINavigationController: @retroactive UIGestureRecognizerDelegate {

    override open func viewDidLoad() {
        super.viewDidLoad()
        self.interactivePopGestureRecognizer?.delegate = self
    }

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        self.viewControllers.count > 1
    }
}
