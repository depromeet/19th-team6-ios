import Foundation
import Observation
import SwiftUI

import DesignSystem
import ShouldIBuyDataProvider
import ShouldIBuyDomain

// MARK: - ChatMember

/// 채팅방 멤버 한 명.
struct ChatMember: Hashable {

    /// 이름.
    let name: String

    /// 프로필 사진. 없으면 이름 첫 글자를 그린다.
    let profileImageURL: URL?

    /// 나인지.
    var isMe = false
}

// MARK: - ChatBadge

/// 살까말까 상태 뱃지.
enum ChatBadge {

    /// 투표중.
    case voting

    /// 구매함.
    case bought

    /// A/B에서 B를 삼.
    case boughtB

    /// 구매 안 함.
    case notBought

    /// 뱃지 글자.
    var title: String {
        switch self {
        case .voting: "투표중"
        case .bought: "구매함"
        case .boughtB: "B 구매함"
        case .notBought: "구매 안 함"
        }
    }

    /// 글자 색. 파랑·빨강은 DS에 공개 토큰이 없어 피그마 값(blue600 #4668C4, red600 #C44646)을 직접 쓴다.
    var foreground: Color {
        switch self {
        case .voting: Color(red: 0x46 / 255, green: 0x68 / 255, blue: 0xC4 / 255)
        case .bought, .boughtB: .brand700
        case .notBought: Color(red: 0xC4 / 255, green: 0x46 / 255, blue: 0x46 / 255)
        }
    }

    /// 배경 색. 파랑·빨강은 피그마 값(blue50 #ECF0FD, red50 #FDECEC)을 직접 쓴다.
    var background: Color {
        switch self {
        case .voting: Color(red: 0xEC / 255, green: 0xF0 / 255, blue: 0xFD / 255)
        case .bought, .boughtB: .brand100
        case .notBought: Color(red: 0xFD / 255, green: 0xEC / 255, blue: 0xEC / 255)
        }
    }
}

// MARK: - ChatShouldIBuyCard

/// 대화에 붙는 살까말까 카드 내용.
struct ChatShouldIBuyCard {

    /// 제목.
    let title: String

    /// 가격 글자. A/B는 두 가격을 나란히.
    let priceText: String

    /// 상품 사진.
    let imageURL: URL?

    /// 상태 뱃지.
    let badge: ChatBadge

    /// 오른쪽 아래 글자("3시간 남음", "투표 마감").
    let footnote: String

    /// 댓글 수.
    let commentCount: Int
}

// MARK: - SharedSpending

/// 내 소비 공유 카드의 한 줄.
struct SharedSpending: Identifiable, Hashable {

    /// 원래 내역의 식별자.
    let id: UUID

    /// 내용.
    let content: String

    /// 금액(양수).
    let amount: Int

    /// 쓴 날짜.
    let date: Date

    /// 카테고리 아이콘 키.
    let iconKey: String?
}

// MARK: - ChatMessage

/// 대화 한 줄.
struct ChatMessage: Identifiable {

    /// 보낸 쪽.
    enum Sender {

        /// 나.
        case me

        /// 친구.
        case friend(ChatMember)

        /// 시스템 알림.
        case system
    }

    /// 내용 종류.
    enum Kind {

        /// 글자.
        case text(String)

        /// 다른 메시지에 단 답장. `target`은 "뭉치의 살까말까"처럼 답장 대상, `quote`는 그 내용.
        case reply(target: String, quote: String, text: String)

        /// 살까말까 카드.
        case shouldIBuy(ChatShouldIBuyCard)

        /// 살까말까 결과 알림.
        case result(message: String, title: String, badge: ChatBadge)

        /// 내 소비 공유.
        case spendingShare([SharedSpending])

        /// 작성자가 올린 살까말까 구매 결과 카드.
        case purchaseResult(headline: String, firstCount: Int, secondCount: Int, comment: String?)
    }

    /// 시각. 미리 넣은 메시지는 채팅방을 연 시각에서 뺀다.
    enum Time {

        /// 채팅방을 연 시각보다 이만큼 전.
        case beforeOpen(TimeInterval)

        /// 정해진 시각.
        case at(Date)
    }

    /// 식별자.
    let id = UUID()

    /// 보낸 쪽.
    let sender: Sender

    /// 내용.
    let kind: Kind

    /// 시각.
    let time: Time

    /// 채팅방을 연 시각 기준으로 실제 시각을 낸다.
    func date(openedAt: Date) -> Date {
        switch self.time {
        case let .beforeOpen(interval): openedAt.addingTimeInterval(-interval)
        case let .at(date): date
        }
    }

    /// 보낸 사람 이름. 시스템이면 `nil`.
    var senderName: String? {
        switch self.sender {
        case .me: "나"
        case let .friend(member): member.name
        case .system: nil
        }
    }
}

// MARK: - ChatStore

/// 방마다 대화를 메모리에 들고 있는 저장소. 앱 전체에 한 벌만 둔다.
@MainActor
@Observable
final class ChatStore {

    /// 방 식별자별 대화.
    private(set) var messagesByRoom: [String: [ChatMessage]] = ChatSeed.messages

    /// 친구 피드백 타이머를 이미 돌렸는지. 앱을 켤 때마다 한 번만 돈다.
    @ObservationIgnored private var hasRunFeedback = false

    /// 소비를 공유하고 내 채팅을 기다리는 방. 이 방에서 내가 글을 보내면 친구 피드백이 시작된다.
    @ObservationIgnored private var feedbackWaitingRoomID: String?

    /// 지금 화면에 떠 있는 채팅방. 이 방이 아닌 곳에 친구 글이 오면 알림을 띄운다.
    @ObservationIgnored var visibleRoomID: String?

    /// 방의 대화.
    func messages(roomID: String) -> [ChatMessage] {
        self.messagesByRoom[roomID] ?? []
    }

    /// 내 소비를 공유한다. 처음 한 번은 공유 뒤 내가 채팅을 보내면 친구 피드백이 붙는다.
    func shareSpending(_ items: [SharedSpending], roomID: String) {
        guard !items.isEmpty else { return }
        self.append(ChatMessage(sender: .me, kind: .spendingShare(items), time: .at(Date())), roomID: roomID)

        guard !self.hasRunFeedback, roomID == ChatSeed.savingsRoomID else { return }
        self.feedbackWaitingRoomID = roomID
    }

    /// 내 글을 보낸다. 소비 공유 뒤 첫 글이면 7초, 12초, 17초 뒤 친구 피드백이 붙는다.
    func sendText(_ text: String, roomID: String, roomName: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        self.append(ChatMessage(sender: .me, kind: .text(trimmed), time: .at(Date())), roomID: roomID)

        guard self.feedbackWaitingRoomID == roomID, !self.hasRunFeedback else { return }
        self.feedbackWaitingRoomID = nil
        self.hasRunFeedback = true

        Task { @MainActor in
            try? await Task.sleep(for: .seconds(7))
            self.receive(from: ChatSeed.yunjae, text: "오빠 돈많아? 점심 8천?", roomID: roomID, roomName: roomName)
            try? await Task.sleep(for: .seconds(5))
            self.receive(from: ChatSeed.seoyeon, text: "요즘 8천이면 싼거지", roomID: roomID, roomName: roomName)
            try? await Task.sleep(for: .seconds(5))
            self.receive(from: ChatSeed.seoyeon, text: "근데 아메리카노는 좀… 윤재처럼 회사 커피 마셔", roomID: roomID, roomName: roomName)
        }
    }

    /// 친구 글을 붙인다. 그 방을 보고 있지 않으면 알림도 띄운다.
    private func receive(from member: ChatMember, text: String, roomID: String, roomName: String) {
        self.append(ChatMessage(sender: .friend(member), kind: .text(text), time: .at(Date())), roomID: roomID)
        if self.visibleRoomID != roomID {
            LocalNotifications.shared.notify(title: roomName, body: "\(member.name): \(text)", roomID: roomID)
        }
    }

    /// 방 대화 맨 아래에 붙인다.
    private func append(_ message: ChatMessage, roomID: String) {
        withAnimation {
            self.messagesByRoom[roomID, default: []].append(message)
        }
    }
}

// MARK: - ChatSeed

/// 채팅방 시드 데이터. 시각은 모두 상대값이라 켤 때마다 같은 화면이 나온다.
enum ChatSeed {

    /// "우리의 절약방" 식별자.
    static let savingsRoomID = "group-0"

    /// 앱을 켠 시각. 마감 시각이 없는 시드 글의 남은 시간을 여기서 잰다.
    static let launchedAt = Date()

    /// 시드 글의 남은 시간(시간). 글에 마감 시각이 없을 때 쓴다.
    static let seedRemainingHours: [ShouldIBuyPost.ID: Double] = [
        "post-headphone": 3,
        "post-headphone-ab": 10,
        "post-airfryer": 24,
        "post-switch": 2
    ]

    /// 글의 마감 시각.
    static func deadline(of post: ShouldIBuyPost) -> Date {
        post.deadline ?? self.launchedAt.addingTimeInterval((self.seedRemainingHours[post.id] ?? 24) * 3600)
    }

    /// 남은 시간 글자. 시간 단위로 올림.
    static func remainingText(until deadline: Date) -> String {
        let hours = Int(ceil(deadline.timeIntervalSinceNow / 3600))
        return hours > 0 ? "\(hours)시간 남음" : "투표 마감"
    }

    /// 살까말까 시드에 있는 프로필 사진.
    private static func profileURL(_ userID: String) -> URL? {
        InMemoryShouldIBuyPostRepository.samplePosts.first { $0.author.id == userID }?.author.profileImageURL
    }

    /// 헤드폰 사진.
    private static var headphoneImageURL: URL? {
        guard case let .single(product) = InMemoryShouldIBuyPostRepository.samplePosts
            .first(where: { $0.id == "post-headphone" })?.voteType else { return nil }
        return product.imageURL
    }

    static let me = ChatMember(name: "나", profileImageURL: profileURL("user-me"), isMe: true)
    static let seoyeon = ChatMember(name: "서연", profileImageURL: profileURL("user-seoyeon"))
    /// 태훈 프로필. 피그마(2738:35070) 사진을 App 리소스에 넣었다.
    static let taehun = ChatMember(
        name: "태훈",
        profileImageURL: Bundle.main.url(forResource: "profile-taehun", withExtension: "jpg")
    )
    static let yunjae = ChatMember(name: "윤재", profileImageURL: profileURL("user-yunjae"))
    static let chaeyeon = ChatMember(name: "채연", profileImageURL: profileURL("user-chaeyeon"))
    static let minsu = ChatMember(name: "민수", profileImageURL: nil)
    static let jiho = ChatMember(name: "지호", profileImageURL: nil)
    static let haneul = ChatMember(name: "하늘", profileImageURL: nil)
    static let jun = ChatMember(name: "준", profileImageURL: nil)

    /// 방별 멤버(나 제외).
    static let friends: [String: [ChatMember]] = [
        "group-0": [seoyeon, taehun, yunjae],
        "group-1": [chaeyeon, minsu],
        "group-2": [seoyeon, jiho, haneul, jun]
    ]

    /// 방 인원(나 포함).
    static func memberCount(roomID: String) -> Int {
        (self.friends[roomID]?.count ?? 0) + 1
    }

    private static let hour: TimeInterval = 3600

    /// 방별 처음 대화.
    static let messages: [String: [ChatMessage]] = [
        "group-0": [
            // 어제
            ChatMessage(
                sender: .friend(seoyeon),
                kind: .shouldIBuy(ChatShouldIBuyCard(
                    title: "겨울 코트 살까?",
                    priceText: "189,000원",
                    imageURL: nil,
                    badge: .bought,
                    footnote: "투표 마감",
                    commentCount: 4
                )),
                time: .beforeOpen(26 * hour)
            ),
            text(yunjae, "18만원이면 한 철 입고 끝나는 거 아님?", minutesBefore: 26 * 60 - 5),
            text(taehun, "ㄴㄴ 코트는 3년 입음 코알못이네", minutesBefore: 26 * 60 - 7),
            text(taehun, "이건 사는게 맞음 ㄱㄱ", minutesBefore: 26 * 60 - 8),
            ChatMessage(
                sender: .system,
                kind: .result(message: "서연님의 살까말까가 끝났어요", title: "겨울 코트 살까?", badge: .bought),
                time: .beforeOpen(25 * hour)
            ),
            ChatMessage(
                sender: .friend(seoyeon),
                kind: .purchaseResult(
                    headline: "서연님이 겨울 코트를 샀어요",
                    firstCount: 3,
                    secondCount: 1,
                    comment: "사라고 한 3명 책임져 ㅋㅋ 잘 입어볼게"
                ),
                time: .beforeOpen(25 * hour - 60)
            ),
            text(taehun, "인증샷 ㄱㄱ", minutesBefore: 25 * 60 - 3),
            text(seoyeon, "내일 입고 감", minutesBefore: 25 * 60 - 4),

            // 오늘
            text(seoyeon, "다들 얼마 썼어..? 나 벌써 3천원 남음..", minutesBefore: 3 * 60 + 8),
            text(taehun, "ㄹㅈㄷ", minutesBefore: 3 * 60 + 7),
            text(yunjae, "굶어라 걍", minutesBefore: 3 * 60 + 6),
            text(seoyeon, "강제 마운자로 오히려좋아", minutesBefore: 3 * 60 + 5),
            text(taehun, "어 소비랭킹 1등 미리 축하해~", minutesBefore: 3 * 60 + 4),
            ChatMessage(
                sender: .friend(seoyeon),
                kind: .shouldIBuy(ChatShouldIBuyCard(
                    title: "통학용 헤드폰 이거 질러도 돼?",
                    priceText: "129,000원",
                    imageURL: headphoneImageURL,
                    badge: .voting,
                    footnote: "3시간 남음",
                    commentCount: 2
                )),
                time: .beforeOpen(3 * hour - 60)
            ),
            text(seoyeon, "3시간 안에 정해줘 제발", minutesBefore: 3 * 60 - 2),
            text(yunjae, "나 어제 무지출함 ㅋㅋ 칭찬해줘", minutesBefore: 2 * 60 + 5),
            text(taehun, "ㄹㅇ? 뭐 먹고 살았냐", minutesBefore: 2 * 60 + 4),
            text(yunjae, "집밥이랑 회사 커피", minutesBefore: 2 * 60 + 3),
            ChatMessage(
                sender: .me,
                kind: .shouldIBuy(ChatShouldIBuyCard(
                    title: "닌텐도 스위치 2 살까?",
                    priceText: "498,000원",
                    imageURL: nil,
                    badge: .voting,
                    footnote: "2시간 남음",
                    commentCount: 3
                )),
                time: .beforeOpen(2 * hour)
            ),
            ChatMessage(
                sender: .friend(taehun),
                kind: .reply(target: "뭉치의 살까말까", quote: "닌텐도 스위치 2 살까?", text: "당장 사서 나랑 포켓몬 ㄱ"),
                time: .beforeOpen(hour)
            ),
            text(seoyeon, "이사람 말 듣지마", minutesBefore: 58),
            text(seoyeon, "작년에 플스 3번켯대", minutesBefore: 58),
            text(taehun, "네번임 ㅅㄱ", minutesBefore: 57),
            ChatMessage(
                sender: .me,
                kind: .shouldIBuy(ChatShouldIBuyCard(
                    title: "러닝화 살까?",
                    priceText: "129,000원",
                    imageURL: nil,
                    badge: .voting,
                    footnote: "24시간 남음",
                    commentCount: 0
                )),
                time: .beforeOpen(60)
            )
        ],
        "group-1": [
            text(chaeyeon, "다들 장 어디서 봄?", minutesBefore: 4 * 60),
            text(minsu, "난 동네 마트 마감세일 노림", minutesBefore: 3 * 60),
            text(chaeyeon, "몇 시부터 함?", minutesBefore: 3 * 60 - 1),
            text(minsu, "8시 넘으면 반값 스티커 붙음", minutesBefore: 3 * 60 - 2)
        ],
        "group-2": [
            text(jiho, "이번 주 모임 몇 시였지?", minutesBefore: 5 * 60),
            text(haneul, "7시! 늦으면 커피 쏘기", minutesBefore: 4 * 60),
            text(jun, "아 나 또 늦을 듯", minutesBefore: 4 * 60 - 1)
        ]
    ]

    /// 친구 글 하나. 채팅방을 연 시각보다 `minutesBefore`분 전.
    private static func text(_ member: ChatMember, _ text: String, minutesBefore: Int) -> ChatMessage {
        ChatMessage(sender: .friend(member), kind: .text(text), time: .beforeOpen(TimeInterval(minutesBefore * 60)))
    }

    /// 일일소비 친구 금액. `nil`은 기록 전. 0은 무지출.
    static let friendDailySpending: [String: (today: [String: Int?], yesterday: [String: Int?])] = [
        "group-0": (
            today: ["서연": 7300, "태훈": 18500, "윤재": nil],
            yesterday: ["서연": 24000, "태훈": 6200, "윤재": 0]
        )
    ]
}

// MARK: - ClosedShouldIBuy

/// 투표가 끝난 살까말까. 채팅방 살까말까 목록의 `투표 완료` 탭에만 나온다.
struct ClosedShouldIBuy: Identifiable {

    /// 식별자.
    let id: String

    /// 올린 사람 이름.
    let authorName: String

    /// 제목.
    let title: String

    /// 단품 가격. A/B면 `nil`.
    let price: Int?

    /// A/B 가격.
    let choicePrices: (a: Int, b: Int)?

    /// A/B 사진.
    let imageURLs: [URL?]

    /// 마감 시각.
    let closedAt: Date

    /// 결과.
    let badge: ChatBadge

    /// 득표 수(첫째 · 둘째).
    let counts: (first: Int, second: Int)

    /// 내가 고른 쪽.
    let myChoice: VoteStatus.Choice?

    /// 댓글 수.
    let commentCount: Int

    /// 시드. 마감은 켠 시각에서 뺀다.
    static let samples: [ClosedShouldIBuy] = {
        let day: TimeInterval = 24 * 3600
        let now = ChatSeed.launchedAt
        return [
            ClosedShouldIBuy(
                id: "closed-coat", authorName: "서연", title: "겨울 코트 살까?", price: 189_000, choicePrices: nil,
                imageURLs: [], closedAt: now.addingTimeInterval(-day), badge: .bought,
                counts: (3, 1), myChoice: .first, commentCount: 4
            ),
            ClosedShouldIBuy(
                id: "closed-keyboard", authorName: "태훈", title: "키보드 뭐 살까?", price: nil, choicePrices: (89000, 129_000),
                imageURLs: [], closedAt: now.addingTimeInterval(-3 * day), badge: .boughtB,
                counts: (1, 3), myChoice: .first, commentCount: 5
            ),
            ClosedShouldIBuy(
                id: "closed-kettle", authorName: "윤재", title: "전기포트 살까?", price: 35000, choicePrices: nil,
                imageURLs: [], closedAt: now.addingTimeInterval(-5 * day), badge: .notBought,
                counts: (1, 3), myChoice: .second, commentCount: 3
            )
        ]
    }()
}
