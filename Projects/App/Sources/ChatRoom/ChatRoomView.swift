import SwiftUI

import DesignSystem
import GroupDomain
import ShouldIBuyDataProvider
import TransactionDataProvider

// MARK: - ChatRoomEnvironment

/// 채팅방 화면들이 같이 쓰는 저장소. `ContentView`가 한 벌만 만들어 넣는다.
struct ChatRoomEnvironment {

    /// 대화 저장소.
    let chatStore: ChatStore

    /// 살까말까 저장소. 그룹 홈과 같은 인스턴스.
    let postRepository: InMemoryShouldIBuyPostRepository

    /// 가계부 내역 저장소.
    let transactionRepository: MockTransactionRepository

    /// 가계부 카테고리 저장소.
    let categoryRepository: MockTransactionCategoryRepository

    /// 살까말까에 투표한 뒤 그룹 홈을 다시 읽게 한다.
    let reloadGroupHome: @MainActor () async -> Void
}

// MARK: - ChatRoomView

/// 그룹 채팅방. 대화, 첨부 메뉴, 소비 공유를 담는다.
struct ChatRoomView: View {

    /// 방.
    let group: GroupSummary

    /// 저장소들.
    let environment: ChatRoomEnvironment

    /// 채팅방을 연 시각. 미리 넣은 메시지 시각을 여기서 뺀다.
    @State private var openedAt = Date()

    /// 첨부 메뉴를 펼쳤는지.
    @State private var isShowingAttachMenu = false

    /// 소비 공유 시트를 띄웠는지.
    @State private var isShowingSpendingShare = false

    /// 살까말까 목록으로 갔는지.
    @State private var isShowingShouldIBuyList = false

    /// 일일소비로 갔는지.
    @State private var isShowingDailySpending = false

    /// 입력 중인 글자.
    @State private var draft = ""

    /// 토스트 글자.
    @State private var toastMessage: String?

    /// 입력창 포커스.
    @FocusState private var isInputFocused: Bool

    /// 이 방 대화.
    private var messages: [ChatMessage] {
        self.environment.chatStore.messages(roomID: self.group.id)
    }

    var body: some View {
        VStack(spacing: 0) {
            self.conversation
            self.inputBar
            if self.isShowingAttachMenu {
                self.attachMenu
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .background(.bgPrimary)
        .plainHeader {
            HStack(spacing: .s4) {
                Text(self.group.name)
                    .foregroundStyle(.textIconPrimaryBk)
                Text(ChatSeed.memberCount(roomID: self.group.id), format: .number)
                    .foregroundStyle(.textIconTertiary)
            }
            .typography(.body2, weight: .semibold)
        } actions: {
            PlainHeaderButton {
                self.isShowingShouldIBuyList = true
            } label: {
                Image(icon: .salkka, size: .s24)
            }
            PlainHeaderButton {
                self.isShowingDailySpending = true
            } label: {
                Image(icon: .receipt, size: .s24)
            }
            PlainHeaderButton {
                self.toastMessage = "준비 중이에요"
            } label: {
                Image(icon: .setting, size: .s24)
            }
        }
        .navigationDestination(isPresented: self.$isShowingShouldIBuyList) {
            ChatShouldIBuyListView(group: self.group, environment: self.environment)
        }
        .navigationDestination(isPresented: self.$isShowingDailySpending) {
            DailySpendingView(group: self.group, environment: self.environment)
        }
        .sheet(isPresented: self.$isShowingSpendingShare) {
            SpendingShareSheet(environment: self.environment) { items in
                self.environment.chatStore.shareSpending(items, roomID: self.group.id)
            }
        }
        .dsToast(self.$toastMessage, bottomPadding: 96)
        .onAppear {
            self.openedAt = Date()
            self.environment.chatStore.visibleRoomID = self.group.id
        }
        .onDisappear {
            if self.environment.chatStore.visibleRoomID == self.group.id {
                self.environment.chatStore.visibleRoomID = nil
            }
        }
    }

    // MARK: 대화

    /// 대화 목록. 새 메시지가 붙으면 맨 아래로 내린다.
    private var conversation: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(Array(self.messages.enumerated()), id: \.element.id) { index, message in
                        if self.startsNewDay(at: index) {
                            Text(self.dayText(message.date(openedAt: self.openedAt)))
                                .typography(.caption1)
                                .foregroundStyle(.textIconTertiary)
                                .padding(.vertical, .s8)
                        }
                        ChatMessageRow(
                            message: message,
                            openedAt: self.openedAt,
                            showsName: self.showsName(at: index),
                            isLastOfRun: self.isLastOfRun(at: index)
                        )
                        .id(message.id)
                        .padding(.top, self.showsName(at: index) && index > 0 ? 8 : 0)
                    }
                }
                .padding(.horizontal, .s16)
                .padding(.vertical, .s12)
                // 여백까지 포함한 맨 아래 표시. 새 메시지가 붙으면 여기로 내린다.
                Color.clear
                    .frame(height: 1)
                    .id(Self.bottomID)
            }
            // 처음 열 때와 사진이 늦게 불려 높이가 바뀔 때도 맨 아래에 붙어 있게 한다.
            .defaultScrollAnchor(.bottom, for: .initialOffset)
            .defaultScrollAnchor(.bottom, for: .sizeChanges)
            .scrollDismissesKeyboard(.interactively)
            .onTapGesture {
                self.isInputFocused = false
                withAnimation { self.isShowingAttachMenu = false }
            }
            .onChange(of: self.messages.count) {
                // 새 메시지가 자리를 잡은 뒤에 내려야 맨 아래 여백까지 보인다.
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(100))
                    withAnimation {
                        proxy.scrollTo(Self.bottomID, anchor: .bottom)
                    }
                }
            }
        }
    }

    /// 대화 맨 아래 표시의 id.
    private static let bottomID = "chat-bottom"

    /// 앞 메시지와 날짜가 다른지.
    private func startsNewDay(at index: Int) -> Bool {
        let date = self.messages[index].date(openedAt: self.openedAt)
        guard index > 0 else { return true }
        let previous = self.messages[index - 1].date(openedAt: self.openedAt)
        return !Calendar.current.isDate(date, inSameDayAs: previous)
    }

    /// 날짜 구분 글자.
    private func dayText(_ date: Date) -> String {
        if Calendar.current.isDateInToday(date) {
            return "오늘"
        }
        if Calendar.current.isDateInYesterday(date) {
            return "어제"
        }
        return date.formatted(.dateTime.month().day().weekday().locale(Locale(identifier: "ko_KR")))
    }

    /// 친구 이름을 위에 보일지. 보낸 사람이 바뀌거나 날짜가 바뀌면 보인다.
    private func showsName(at index: Int) -> Bool {
        let message = self.messages[index]
        guard case .friend = message.sender else { return false }
        guard index > 0, !self.startsNewDay(at: index) else { return true }
        return self.messages[index - 1].senderName != message.senderName
    }

    /// 같은 사람이 이어 보낸 묶음의 마지막인지. 프로필과 시각을 여기에만 붙인다.
    private func isLastOfRun(at index: Int) -> Bool {
        guard index + 1 < self.messages.count else { return true }
        let next = self.messages[index + 1]
        if self.startsNewDay(at: index + 1) {
            return true
        }
        return next.senderName != self.messages[index].senderName
    }

    // MARK: 입력

    /// 아래 입력 줄.
    private var inputBar: some View {
        HStack(spacing: .s8) {
            Button {
                self.isInputFocused = false
                withAnimation(.snappy) {
                    self.isShowingAttachMenu.toggle()
                }
            } label: {
                IconView(self.isShowingAttachMenu ? .close : .plus, size: .s24)
                    .foregroundStyle(.textIconPrimaryBk)
                    .frame(width: 40, height: 40)
                    .overlay(Circle().stroke(Color.borderDefault))
            }
            .buttonStyle(.dsPress)

            HStack(spacing: .s8) {
                TextField("메시지 보내기", text: self.$draft)
                    .typography(.body3)
                    .focused(self.$isInputFocused)
                    .submitLabel(.send)
                    .onSubmit(self.send)
                Button(action: self.send) {
                    IconView(.arrowUp, size: .s20)
                        .foregroundStyle(.textIconPrimaryWt)
                        .frame(width: 32, height: 32)
                        .background(self.draft.isEmpty ? Color.bgDisabled : .brand600, in: .circle)
                }
                .buttonStyle(.dsPress)
            }
            .padding(.leading, .s16)
            .padding(.trailing, .s4)
            .frame(minHeight: 44)
            .background(.bgPrimary, in: .capsule)
        }
        .padding(.horizontal, .s16)
        .padding(.vertical, .s12)
        .background(.bgWt)
        .onChange(of: self.isInputFocused) {
            if self.isInputFocused {
                withAnimation { self.isShowingAttachMenu = false }
            }
        }
    }

    /// 입력한 글을 보낸다.
    private func send() {
        guard !self.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        self.environment.chatStore.sendText(self.draft, roomID: self.group.id, roomName: self.group.name)
        self.draft = ""
    }

    /// 첨부 메뉴. 사진 / 소비공유 / 살까말까.
    private var attachMenu: some View {
        HStack {
            self.attachItem(icon: .image, title: "사진") {
                self.toastMessage = "준비 중이에요"
            }
            self.attachItem(icon: .wallet, title: "소비공유") {
                self.isShowingSpendingShare = true
                withAnimation { self.isShowingAttachMenu = false }
            }
            self.attachItem(icon: .salkkaThumbs, title: "살까말까") {
                self.toastMessage = "준비 중이에요"
            }
        }
        .padding(.top, .s24)
        .padding(.bottom, .s32)
        .background(.bgWt)
    }

    /// 첨부 메뉴 칸 하나.
    private func attachItem(icon: Icon, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: .s8) {
                IconView(icon, size: .s24)
                    .foregroundStyle(.textIconPrimaryBk)
                    .frame(width: 56, height: 56)
                    .background(.bgSecondary, in: .circle)
                Text(title)
                    .typography(.caption1)
                    .foregroundStyle(.textIconPrimaryBk)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.dsPress)
    }
}

// MARK: - ChatMessageRow

/// 대화 한 줄. 보낸 쪽에 따라 왼쪽 / 오른쪽 / 가운데에 놓는다.
private struct ChatMessageRow: View {

    /// 메시지.
    let message: ChatMessage

    /// 채팅방을 연 시각.
    let openedAt: Date

    /// 이름을 위에 보일지.
    let showsName: Bool

    /// 묶음의 마지막인지.
    let isLastOfRun: Bool

    var body: some View {
        switch self.message.sender {
        case .me:
            HStack(alignment: .bottom, spacing: .s8) {
                Spacer(minLength: 48)
                if self.isLastOfRun {
                    self.timeText
                }
                self.content(isMine: true)
            }
        case let .friend(member):
            HStack(alignment: .bottom, spacing: .s8) {
                Group {
                    if self.isLastOfRun {
                        ChatAvatar(member: member, size: 40)
                    } else {
                        Color.clear
                    }
                }
                .frame(width: 40, height: 40)
                VStack(alignment: .leading, spacing: .s6) {
                    if self.showsName {
                        Text(member.name)
                            .typography(.caption1)
                            .foregroundStyle(.textIconSecondary)
                    }
                    self.content(isMine: false)
                }
                if self.isLastOfRun {
                    self.timeText
                }
                Spacer(minLength: 0)
            }
        case .system:
            self.content(isMine: false)
                .padding(.leading, 48)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// 보낸 시각.
    private var timeText: some View {
        Text(self.message.date(openedAt: self.openedAt)
            .formatted(.dateTime.hour().minute().locale(Locale(identifier: "ko_KR"))))
            .typography(.caption2)
            .foregroundStyle(.textIconTertiary)
            .fixedSize()
    }

    /// 내용.
    @ViewBuilder
    private func content(isMine: Bool) -> some View {
        switch self.message.kind {
        case let .text(text):
            Text(text)
                .typography(.body3)
                .foregroundStyle(isMine ? Color.textIconPrimaryWt : .textIconPrimaryBk)
                .padding(.horizontal, .s16)
                .padding(.vertical, .s8)
                .background(isMine ? Color.brand700 : .bgWt, in: .rect(cornerRadius: 20))
        case let .reply(target, quote, text):
            VStack(alignment: .leading, spacing: .s8) {
                VStack(alignment: .leading, spacing: .s2) {
                    HStack(spacing: .s2) {
                        IconView(.reply, size: .s12)
                        Text("\(target)에 답장")
                    }
                    .typography(.caption2, weight: .semibold)
                    Text(quote)
                        .typography(.caption2)
                        .lineLimit(1)
                }
                .foregroundStyle(isMine ? Color.textIconPrimaryWt.opacity(0.7) : .textIconTertiary)
                Rectangle()
                    .fill(isMine ? Color.textIconPrimaryWt.opacity(0.3) : .borderSubtle)
                    .frame(height: 1)
                Text(text)
                    .typography(.body3)
                    .foregroundStyle(isMine ? Color.textIconPrimaryWt : .textIconPrimaryBk)
            }
            .fixedSize(horizontal: true, vertical: false)
            .padding(.horizontal, .s16)
            .padding(.vertical, .s12)
            .background(isMine ? Color.brand700 : .bgWt, in: .rect(cornerRadius: 20))
        case let .shouldIBuy(card):
            ChatShouldIBuyCardView(
                card: card,
                ownerText: isMine ? "내 살까말까" : "\(self.message.senderName ?? "")의 살까말까"
            )
        case let .result(message, title, badge):
            HStack(spacing: .s8) {
                VStack(alignment: .leading, spacing: .s2) {
                    Text(message)
                        .typography(.caption1, weight: .medium)
                        .foregroundStyle(.textIconPrimaryBk)
                    HStack(spacing: .s2) {
                        IconView(.reply, size: .s12)
                        Text(title)
                            .typography(.caption2)
                    }
                    .foregroundStyle(.textIconTertiary)
                    .lineLimit(1)
                }
                ChatBadgeView(badge: badge)
            }
            .padding(.horizontal, .s12)
            .padding(.vertical, .s8)
            .frame(maxWidth: 280, alignment: .leading)
            .background(.bgSecondary, in: .rect(cornerRadius: 12))
        case let .spendingShare(items):
            SpendingShareCardView(items: items)
        case let .purchaseResult(headline, firstCount, secondCount, comment):
            PurchaseResultCardView(
                headline: headline,
                firstCount: firstCount,
                secondCount: secondCount,
                comment: comment
            )
        }
    }
}

// MARK: - ChatShouldIBuyCardView

/// 대화 속 살까말까 카드.
private struct ChatShouldIBuyCardView: View {

    /// 내용.
    let card: ChatShouldIBuyCard

    /// "서연의 살까말까" / "내 살까말까".
    let ownerText: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: .s4) {
                IconView(.salkka, size: .s16)
                Text(self.ownerText)
                    .typography(.caption1)
                Spacer(minLength: 8)
                ChatBadgeView(badge: self.card.badge)
            }
            .foregroundStyle(.textIconSecondary)

            HStack(alignment: .top, spacing: .s12) {
                if let imageURL = self.card.imageURL {
                    ChatRemoteImage(url: imageURL)
                        .frame(width: 64, height: 64)
                        .clipShape(.rect(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.borderSubtle))
                }
                VStack(alignment: .leading, spacing: .s4) {
                    Text(self.card.title)
                        .typography(.body3, weight: .semibold)
                        .foregroundStyle(.textIconPrimaryBk)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(self.card.priceText)
                        .typography(.caption1, weight: .semibold)
                        .foregroundStyle(.textIconPrimaryBk)
                }
            }
            .padding(.top, .s12)

            Divider()
                .padding(.vertical, .s12)

            HStack(spacing: .s4) {
                IconView(.chat, size: .s16)
                Text(self.card.commentCount, format: .number)
                    .typography(.caption1)
                Spacer()
                Text(self.card.footnote)
                    .typography(.caption2)
            }
            .foregroundStyle(.textIconSecondary)
        }
        .padding(.s16)
        .frame(width: 240)
        .background(.bgWt, in: .rect(cornerRadius: 20))
    }
}

// MARK: - PurchaseResultCardView

/// 대화 속 살까말까 구매 결과 카드. 결정과 투표 결과, 작성자의 한마디를 보여 준다.
private struct PurchaseResultCardView: View {

    let headline: String

    let firstCount: Int

    let secondCount: Int

    let comment: String?

    var body: some View {
        VStack(alignment: .leading, spacing: .s12) {
            HStack(spacing: .s4) {
                IconView(.salkka, size: .s16)
                Text("살까말까 결과")
                    .typography(.caption1)
            }
            .foregroundStyle(.textIconSecondary)

            VStack(alignment: .leading, spacing: .s4) {
                Text(self.headline)
                    .typography(.body2, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                Text("투표 결과는 사 \(self.firstCount) : 사지마 \(self.secondCount)이었어요")
                    .typography(.caption1)
                    .foregroundStyle(.textIconSecondary)
            }

            HStack(spacing: .s6) {
                self.countCapsule(
                    icon: .like,
                    title: "사",
                    count: self.firstCount,
                    isWinner: self.firstCount >= self.secondCount
                )
                self.countCapsule(
                    icon: .dislike,
                    title: "사지마",
                    count: self.secondCount,
                    isWinner: self.secondCount > self.firstCount
                )
            }

            if let comment = self.comment {
                Text("\u{201C}\(comment)\u{201D}")
                    .typography(.body3)
                    .foregroundStyle(.textIconPrimaryBk)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.s12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.bgSecondary, in: .rect(cornerRadius: 12))
            }
        }
        .padding(.s16)
        .frame(width: 240)
        .background(.bgWt, in: .rect(cornerRadius: 20))
    }

    /// 사 / 사지마 표 수 한 칸. 표를 더 받은 쪽을 브랜드색으로 칠한다.
    private func countCapsule(icon: Icon, title: String, count: Int, isWinner: Bool) -> some View {
        HStack(spacing: .s4) {
            IconView(icon, size: .s16)
            Text(title)
            Text(count, format: .number)
        }
        .typography(.caption1, weight: .semibold)
        .foregroundStyle(isWinner ? Color.brand700 : .textIconSecondary)
        .frame(maxWidth: .infinity, minHeight: 32)
        .background(isWinner ? Color.brand50 : .bgSecondary, in: .capsule)
    }
}

// MARK: - SpendingShareCardView

/// 대화 속 내 소비 공유 카드.
private struct SpendingShareCardView: View {

    /// 공유한 줄들.
    let items: [SharedSpending]

    var body: some View {
        VStack(alignment: .leading, spacing: .s12) {
            HStack(spacing: .s4) {
                IconView(.wallet, size: .s16)
                Text("내 소비 공유")
                    .typography(.caption1)
            }
            .foregroundStyle(.textIconSecondary)

            ForEach(self.items) { item in
                HStack(spacing: .s12) {
                    IconView(CategoryIcon(iconKey: item.iconKey), size: .s24)
                        .frame(width: 40, height: 40)
                        .background(.bgSecondary, in: .circle)
                    VStack(alignment: .leading, spacing: .s2) {
                        // 내용은 잘리지 않게 다 보이되, 너무 긴 글은 이 폭에서 말줄임한다.
                        Text(item.content)
                            .typography(.body3, weight: .medium)
                            .foregroundStyle(.textIconPrimaryBk)
                            .lineLimit(1)
                            .frame(maxWidth: 120, alignment: .leading)
                        Text(item.date.formatted(.dateTime.month().day().locale(Locale(identifier: "ko_KR"))))
                            .typography(.caption2)
                            .foregroundStyle(.textIconTertiary)
                    }
                    Spacer(minLength: 8)
                    Text("-\(item.amount.formatted())원")
                        .typography(.body3, weight: .semibold)
                        .foregroundStyle(.textIconPrimaryBk)
                        .fixedSize()
                }
                // 가장 넓은 줄에 폭을 맞춰 금액이 오른쪽 끝에 정렬되게 한다.
                .frame(maxWidth: .infinity)
            }

            // 카드 최소 폭(240 - 좌우 여백 32).
            Color.clear.frame(width: 208, height: 0)
        }
        // 내용 폭만큼 카드를 키운다. 최소 240, 내용이 길면 더 넓어진다.
        .fixedSize(horizontal: true, vertical: false)
        .padding(.s16)
        .background(.bgWt, in: .rect(cornerRadius: 20))
    }
}

// MARK: - ChatBadgeView

/// 살까말까 상태 뱃지.
struct ChatBadgeView: View {

    /// 뱃지.
    let badge: ChatBadge

    var body: some View {
        Text(self.badge.title)
            .typography(.caption2, weight: .semibold)
            .foregroundStyle(self.badge.foreground)
            .padding(.horizontal, .s6)
            .padding(.vertical, .s2)
            .background(self.badge.background, in: .capsule)
            .fixedSize()
    }
}

// MARK: - ChatAvatar

/// 동그란 프로필. 사진이 없으면 이름 첫 글자.
struct ChatAvatar: View {

    /// 멤버.
    let member: ChatMember

    /// 지름.
    let size: CGFloat

    var body: some View {
        Group {
            if let url = self.member.profileImageURL {
                ChatRemoteImage(url: url)
            } else {
                Text(String(self.member.name.prefix(1)))
                    .font(.system(size: self.size * 0.4, weight: .semibold))
                    .foregroundStyle(.brand700)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.brand100)
            }
        }
        .frame(width: self.size, height: self.size)
        .clipShape(.circle)
    }
}

// MARK: - ChatRemoteImage

/// 주소의 사진을 채워 그린다.
struct ChatRemoteImage: View {

    /// 사진 주소.
    let url: URL?

    var body: some View {
        Color.bgSecondary
            .overlay {
                AsyncImage(url: self.url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    IconView(.image, size: .s20)
                        .foregroundStyle(.textIconTertiary)
                }
            }
            .clipped()
    }
}
