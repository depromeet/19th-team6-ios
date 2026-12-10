import SwiftUI

import DesignSystem
import GroupDomain
import ShouldIBuyDataProvider
import ShouldIBuyDomain

// MARK: - ChatShouldIBuyListView

/// 채팅방의 살까말까 목록. `투표중` / `투표 완료` / `내 고민`.
struct ChatShouldIBuyListView: View {

    /// 목록 탭.
    enum Tab: CaseIterable {

        /// 투표중.
        case voting

        /// 투표 완료.
        case closed

        /// 내 고민.
        case mine

        /// 탭 이름.
        var title: String {
            switch self {
            case .voting: "투표중"
            case .closed: "투표 완료"
            case .mine: "내 고민"
            }
        }
    }

    /// 방.
    let group: GroupSummary

    /// 저장소들.
    let environment: ChatRoomEnvironment

    /// 고른 탭.
    @State private var selectedTab = Tab.voting

    /// 이 방의 투표중 글.
    @State private var votingPosts: [ShouldIBuyPost] = []

    /// 투표 응답을 기다리는 글.
    @State private var votingPostIDs: Set<ShouldIBuyPost.ID> = []

    /// 이 방의 투표 완료 글.
    private var closedPosts: [ClosedShouldIBuy] {
        self.group.id == ChatSeed.savingsRoomID ? ClosedShouldIBuy.samples : []
    }

    /// 내 고민.
    private var myPosts: [ShouldIBuyPost] {
        self.votingPosts.filter(\.isMine)
    }

    var body: some View {
        VStack(spacing: 0) {
            self.tabBar
            ScrollView {
                LazyVStack(spacing: 12) {
                    switch self.selectedTab {
                    case .voting:
                        ForEach(self.votingPosts) { self.votingCard($0) }
                    case .closed:
                        ForEach(self.closedPosts) { self.closedCard($0) }
                    case .mine:
                        ForEach(self.myPosts) { self.votingCard($0) }
                    }
                }
                .padding(.s16)
            }
            .overlay {
                if self.count(of: self.selectedTab) == 0 {
                    Text("아직 살까말까가 없어요")
                        .typography(.body3)
                        .foregroundStyle(.textIconTertiary)
                }
            }
        }
        .background(.bgPrimary)
        .navigationTitle("살까말까")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)
        .toolbar(.hidden, for: .tabBar)
        .task {
            await self.load()
        }
    }

    /// 탭 줄.
    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { tab in
                let isSelected = tab == self.selectedTab
                Button {
                    self.selectedTab = tab
                } label: {
                    HStack(spacing: .s4) {
                        Text(tab.title)
                        Text(self.count(of: tab), format: .number)
                            .foregroundStyle(isSelected ? Color.brand600 : .textIconTertiary)
                    }
                    .typography(.body3, weight: .semibold)
                    .foregroundStyle(isSelected ? Color.textIconPrimaryBk : .textIconTertiary)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .overlay(alignment: .bottom) {
                        Rectangle()
                            .fill(isSelected ? Color.textIconPrimaryBk : .clear)
                            .frame(height: 2)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
        .background(.bgWt)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color.borderSubtle).frame(height: 1)
        }
    }

    /// 탭의 글 수.
    private func count(of tab: Tab) -> Int {
        switch tab {
        case .voting: self.votingPosts.count
        case .closed: self.closedPosts.count
        case .mine: self.myPosts.count
        }
    }

    /// 살까말까 저장소에서 이 방의 글을 읽는다.
    private func load() async {
        let posts = (try? await self.environment.postRepository.fetchVotingPosts()) ?? []
        self.votingPosts = posts.filter { $0.groupID == self.group.id }
    }

    /// 투표한다. 저장소에 반영하고 목록과 그룹 홈을 다시 읽는다.
    private func vote(_ choice: VoteStatus.Choice, post: ShouldIBuyPost) {
        guard self.votingPostIDs.insert(post.id).inserted else { return }
        Task {
            defer { self.votingPostIDs.remove(post.id) }
            let useCase = VoteUseCaseImpl(repository: self.environment.postRepository)
            _ = try? await useCase.execute(postID: post.id, choice: choice, currentChoice: post.voteStatus.myChoice)
            await self.load()
            await self.environment.reloadGroupHome()
        }
    }

    // MARK: 카드

    /// 투표중 카드.
    private func votingCard(_ post: ShouldIBuyPost) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            self.cardHeader(
                name: post.isMine ? "나" : post.author.nickname,
                tag: post.isMine ? AnyView(self.myTag) : nil,
                trailing: ChatSeed.remainingText(until: ChatSeed.deadline(of: post))
            )
            HStack(alignment: .center, spacing: .s12) {
                self.thumbnail(of: post.voteType)
                VStack(alignment: .leading, spacing: .s4) {
                    Text(post.title)
                        .typography(.body3, weight: .semibold)
                        .foregroundStyle(.textIconPrimaryBk)
                        .lineLimit(1)
                    self.priceView(post.voteType)
                    self.commentCount(post.commentCount)
                }
            }
            .padding(.vertical, .s16)
            if post.isMine {
                self.myResult(post)
            } else {
                VoteButtonGroup(
                    left: self.items(post.voteType, status: post.voteStatus).left,
                    right: self.items(post.voteType, status: post.voteStatus).right,
                    selection: post.voteStatus.myChoice.map { $0 == .first ? .left : .right }
                ) { side in
                    self.vote(side == .left ? .first : .second, post: post)
                }
            }
        }
        .padding(.s16)
        .background(.bgWt, in: .rect(cornerRadius: 20))
    }

    /// 투표 완료 카드.
    private func closedCard(_ post: ClosedShouldIBuy) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            self.cardHeader(
                name: post.authorName,
                tag: AnyView(ChatBadgeView(badge: post.badge)),
                trailing: "\(post.closedAt.formatted(.dateTime.month().day().locale(Locale(identifier: "ko_KR")))) 마감"
            )
            VStack(alignment: .leading, spacing: .s4) {
                Text(post.title)
                    .typography(.body3, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                    .lineLimit(1)
                if let price = post.price {
                    Text("\(price.formatted())원")
                        .typography(.caption1, weight: .semibold)
                        .foregroundStyle(.textIconPrimaryBk)
                } else if let prices = post.choicePrices {
                    self.choicePrices(a: prices.a, b: prices.b)
                }
                self.commentCount(post.commentCount)
            }
            .padding(.vertical, .s16)
            self.closedResult(post)
        }
        .padding(.s16)
        .background(.bgWt, in: .rect(cornerRadius: 20))
    }

    /// 카드 머리. 이름, 태그, 오른쪽 글자, 아래 구분선.
    private func cardHeader(name: String, tag: AnyView?, trailing: String) -> some View {
        VStack(spacing: .s12) {
            HStack(spacing: .s6) {
                Text(name)
                    .typography(.caption1, weight: .medium)
                    .foregroundStyle(.textIconPrimaryBk)
                if let tag {
                    tag
                }
                Spacer()
                Text(trailing)
                    .typography(.caption2)
                    .foregroundStyle(.textIconTertiary)
            }
            Divider()
        }
    }

    /// "내 고민" 태그.
    private var myTag: some View {
        Text("내 고민")
            .typography(.caption2, weight: .semibold)
            .foregroundStyle(.brand600)
            .padding(.horizontal, .s6)
            .padding(.vertical, .s2)
            .background(.brand50, in: .capsule)
    }

    /// 상품 사진. 없으면 그리지 않는다.
    @ViewBuilder
    private func thumbnail(of voteType: ShouldIBuyPost.VoteType) -> some View {
        switch voteType {
        case let .single(product):
            if product.imageURL != nil {
                ChatRemoteImage(url: product.imageURL)
                    .frame(width: 64, height: 64)
                    .clipShape(.rect(cornerRadius: 12))
            }
        case let .choice(a, b):
            if a.imageURL != nil || b.imageURL != nil {
                ZStack(alignment: .topLeading) {
                    ChatRemoteImage(url: a.imageURL)
                        .frame(width: 44, height: 44)
                        .clipShape(.rect(cornerRadius: 8))
                    ChatRemoteImage(url: b.imageURL)
                        .frame(width: 44, height: 44)
                        .clipShape(.rect(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.bgWt, lineWidth: 2))
                        .offset(x: 20, y: 20)
                }
                .frame(width: 64, height: 64, alignment: .topLeading)
            }
        }
    }

    /// 가격.
    @ViewBuilder
    private func priceView(_ voteType: ShouldIBuyPost.VoteType) -> some View {
        switch voteType {
        case let .single(product):
            Text("\(product.price.formatted())원")
                .typography(.caption1, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)
        case let .choice(a, b):
            self.choicePrices(a: a.price, b: b.price)
        }
    }

    /// A/B 가격을 나란히.
    private func choicePrices(a: Int, b: Int) -> some View {
        HStack(spacing: .s8) {
            ForEach([("A", a), ("B", b)], id: \.0) { label, price in
                HStack(spacing: .s4) {
                    Text(label)
                        .foregroundStyle(.textIconTertiary)
                    Text("\(price.formatted())원")
                        .foregroundStyle(.textIconPrimaryBk)
                }
            }
        }
        .typography(.caption1, weight: .semibold)
    }

    /// 댓글 수.
    private func commentCount(_ count: Int) -> some View {
        HStack(spacing: .s2) {
            IconView(.chat, size: .s16)
            Text(count, format: .number)
                .typography(.caption2)
        }
        .foregroundStyle(.textIconTertiary)
    }

    /// 투표 버튼 값.
    private func items(
        _ voteType: ShouldIBuyPost.VoteType,
        status: VoteStatus
    ) -> (left: VoteButtonGroup.Item, right: VoteButtonGroup.Item) {
        switch voteType {
        case .single:
            (
                .init(title: "사", icon: .like, count: status.firstCount),
                .init(title: "사지마", icon: .dislike, count: status.secondCount)
            )
        case .choice:
            (.init(title: "A", count: status.firstCount), .init(title: "B", count: status.secondCount))
        }
    }

    /// 내 글 결과. 누를 수 없다.
    @ViewBuilder
    private func myResult(_ post: ShouldIBuyPost) -> some View {
        let status = post.voteStatus
        if status.firstCount + status.secondCount == 0 {
            Text("아직 투표한 사람이 없어요")
                .typography(.body3, weight: .semibold)
                .foregroundStyle(.textIconTertiary)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(.bgSecondary, in: .capsule)
        } else {
            self.resultBar(
                voteType: post.voteType,
                counts: (status.firstCount, status.secondCount),
                myChoice: nil
            )
        }
    }

    /// 투표 완료 결과.
    private func closedResult(_ post: ClosedShouldIBuy) -> some View {
        let voteType: ShouldIBuyPost.VoteType = post.choicePrices.map {
            .choice(optionA: .init(imageURL: nil, price: $0.a), optionB: .init(imageURL: nil, price: $0.b))
        } ?? .single(.init(imageURL: nil, price: post.price ?? 0))
        return self.resultBar(voteType: voteType, counts: post.counts, myChoice: post.myChoice)
    }

    /// 득표 비율대로 나눈 회색 결과 칸 두 개.
    private func resultBar(
        voteType: ShouldIBuyPost.VoteType,
        counts: (first: Int, second: Int),
        myChoice: VoteStatus.Choice?
    ) -> some View {
        let isSingle = if case .single = voteType { true } else { false }
        let total = max(counts.first + counts.second, 1)
        return GeometryReader { proxy in
            let available = proxy.size.width - 8
            let minimum: CGFloat = isSingle ? 80 : 68
            let firstWidth = min(max(available * CGFloat(counts.first) / CGFloat(total), minimum), available - minimum)
            HStack(spacing: .s8) {
                self.resultCapsule(
                    icon: isSingle ? .like : nil,
                    title: isSingle ? "사" : "A",
                    count: counts.first,
                    isMine: myChoice == .first
                )
                .frame(width: firstWidth)
                self.resultCapsule(
                    icon: isSingle ? .dislike : nil,
                    title: isSingle ? "사지마" : "B",
                    count: counts.second,
                    isMine: myChoice == .second
                )
            }
        }
        .frame(height: 48)
    }

    /// 결과 칸 하나. 내가 고른 쪽만 이름을 보인다.
    private func resultCapsule(icon: Icon?, title: String, count: Int, isMine: Bool) -> some View {
        HStack(spacing: .s4) {
            if let icon {
                IconView(icon, size: .s20)
            }
            if isMine || icon == nil {
                Text(title)
            }
            Text(count, format: .number)
        }
        .typography(.body3, weight: .semibold)
        .lineLimit(1)
        .foregroundStyle(.textIconPrimaryWt)
        .frame(maxWidth: .infinity, minHeight: 48)
        .background(isMine ? Color.textIconTertiary : .bgDisabled, in: .capsule)
    }
}
