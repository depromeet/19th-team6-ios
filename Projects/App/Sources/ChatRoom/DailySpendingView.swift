import SwiftUI

import DesignSystem
import GroupDomain
import TransactionDataProvider
import TransactionDomain

// MARK: - DailySpendingView

/// 방 멤버의 날짜별 지출 합계. 오늘과 어제 카드.
struct DailySpendingView: View {

    /// 카드 한 장의 한 줄.
    struct Entry: Identifiable {

        /// 멤버.
        let member: ChatMember

        /// 지출 합계. `nil`이면 기록 전.
        let amount: Int?

        /// 식별자.
        var id: String { self.member.name }
    }

    /// 방.
    let group: GroupSummary

    /// 저장소들.
    let environment: ChatRoomEnvironment

    /// 오늘 카드.
    @State private var today: [Entry] = []

    /// 어제 카드.
    @State private var yesterday: [Entry] = []

    /// 한국어 날짜 형식에 쓰는 로케일.
    private let locale = Locale(identifier: "ko_KR")

    var body: some View {
        ScrollView {
            VStack(spacing: .s16) {
                self.card(date: Date(), isToday: true, entries: self.today)
                if let yesterdayDate = Calendar.current.date(byAdding: .day, value: -1, to: Date()) {
                    self.card(date: yesterdayDate, isToday: false, entries: self.yesterday)
                }
            }
            .padding(.s16)
        }
        .background(.bgPrimary)
        .navigationTitle("일일 소비")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)
        .toolbar(.hidden, for: .tabBar)
        .task {
            await self.load()
        }
    }

    /// 날짜 카드.
    private func card(date: Date, isToday: Bool, entries: [Entry]) -> some View {
        ReceiptCard {
            HStack(spacing: .s4) {
                Text(date.formatted(.dateTime.month().day().weekday().locale(self.locale)))
                if isToday {
                    Text("오늘")
                }
                Spacer()
                if isToday {
                    HStack(spacing: .s4) {
                        Circle()
                            .fill(.brand500)
                            .frame(width: 6, height: 6)
                        Text("실시간")
                            .typography(.caption2, weight: .semibold)
                            .foregroundStyle(.brand600)
                    }
                    .padding(.horizontal, .s8)
                    .padding(.vertical, .s4)
                    .background(.brand50, in: .capsule)
                }
            }
            .typography(.body2, weight: .semibold)
            .foregroundStyle(.textIconPrimaryBk)
            .padding(.horizontal, .s16)
            .padding(.vertical, .s16)

            VStack(spacing: .s8) {
                ForEach(entries) { entry in
                    HStack(spacing: .s8) {
                        ChatAvatar(member: entry.member, size: 20)
                        Text(entry.member.name)
                            .typography(.caption1)
                            .foregroundStyle(.textIconSecondary)
                            .fixedSize()
                        Line()
                            .stroke(Color.borderDefault, style: StrokeStyle(lineWidth: 1, dash: [2, 3]))
                            .frame(height: 1)
                        if let amount = entry.amount {
                            Text(amount == 0 ? "0원" : "-\(amount.formatted())원")
                                .typography(.body3, weight: .semibold)
                                .foregroundStyle(.textIconPrimaryBk)
                                .fixedSize()
                        } else {
                            Text("기록 전")
                                .typography(.body3)
                                .foregroundStyle(.textIconTertiary)
                                .fixedSize()
                        }
                    }
                }
            }
            .padding(.horizontal, .s16)
            .padding(.top, .s12)
            .padding(.bottom, .s24)
        }
    }

    /// 친구 시드와 가계부 지출 합계로 카드를 만든다. 많이 쓴 순, 기록 전은 맨 아래.
    private func load() async {
        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())
        guard let yesterdayStart = calendar.date(byAdding: .day, value: -1, to: todayStart),
              let tomorrowStart = calendar.date(byAdding: .day, value: 1, to: todayStart),
              let categories = try? await self.environment.categoryRepository.fetchCategories(),
              let transactions = try? await self.environment.transactionRepository.fetchTransactions(
                  in: DateInterval(start: yesterdayStart, end: tomorrowStart)
              )
        else { return }

        let expenseIDs = Set(categories.filter { $0.type == .expense }.map(\.id))
        let expenses = transactions.filter { expenseIDs.contains($0.categoryID) }
        let myToday = expenses.filter { $0.date >= todayStart }.reduce(0) { $0 + $1.amount }
        let myYesterday = expenses.filter { $0.date < todayStart }.reduce(0) { $0 + $1.amount }

        let friends = ChatSeed.friends[self.group.id] ?? []
        let seed = ChatSeed.friendDailySpending[self.group.id]

        func entries(me: Int, friendAmounts: [String: Int?]?) -> [Entry] {
            let friendEntries = friends.map { friend in
                Entry(member: friend, amount: friendAmounts?[friend.name] ?? nil)
            }
            return ([Entry(member: ChatSeed.me, amount: me)] + friendEntries)
                .sorted { ($0.amount ?? -1) > ($1.amount ?? -1) }
        }

        self.today = entries(me: myToday, friendAmounts: seed?.today)
        self.yesterday = entries(me: myYesterday, friendAmounts: seed?.yesterday)
    }
}

// MARK: - Line

/// 가로 점선용 선.
private struct Line: Shape {

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.width, y: rect.midY))
        return path
    }
}
