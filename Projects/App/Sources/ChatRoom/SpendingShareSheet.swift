import SwiftUI

import DesignSystem
import TransactionDataProvider
import TransactionDomain

// MARK: - SpendingShareSheet

/// 이번 달 지출을 날짜별로 보여 주고, 골라서 채팅방에 공유하는 시트.
struct SpendingShareSheet: View {

    /// 저장소들.
    let environment: ChatRoomEnvironment

    /// 고른 줄을 넘긴다.
    let onShare: ([SharedSpending]) -> Void

    @Environment(\.dismiss) private var dismiss

    /// 날짜별 묶음. 최근 날짜가 위.
    @State private var sections: [(day: Date, items: [SharedSpending])] = []

    /// 고른 줄.
    @State private var selectedIDs: [UUID] = []

    /// 한국어 날짜 형식에 쓰는 로케일.
    private let locale = Locale(identifier: "ko_KR")

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("\(Date().formatted(.dateTime.month(.wide).locale(self.locale))) 소비 공유")
                    .typography(.body1, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                Spacer()
                IconButton(.close, accessibilityLabel: "닫기") {
                    self.dismiss()
                }
            }
            .padding(.leading, .s16)
            .padding(.trailing, .s4)
            .padding(.top, .s20)
            Text("이번 달 내역 중 공유할 소비를 골라주세요")
                .typography(.caption1)
                .foregroundStyle(.textIconTertiary)
                .padding(.horizontal, .s16)

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(self.sections, id: \.day) { section in
                        Text(section.day.formatted(.dateTime.month().day().weekday().locale(self.locale)))
                            .typography(.caption1)
                            .foregroundStyle(.textIconTertiary)
                            .padding(.top, .s20)
                            .padding(.bottom, .s4)
                        ForEach(section.items) { item in
                            self.row(item)
                        }
                    }
                }
                .padding(.horizontal, .s16)
                .padding(.bottom, .s16)
            }
            .overlay {
                if self.sections.isEmpty {
                    Text("이번 달 지출 내역이 없어요")
                        .typography(.body3)
                        .foregroundStyle(.textIconTertiary)
                }
            }

            Button(self.selectedIDs.isEmpty ? "공유할 소비를 골라주세요" : "\(self.selectedIDs.count)개 공유하기") {
                let all = self.sections.flatMap(\.items)
                let items = all.filter { self.selectedIDs.contains($0.id) }
                    .sorted { $0.date > $1.date }
                self.onShare(items)
                self.dismiss()
            }
            .buttonStyle(.ds(.primary))
            .disabled(self.selectedIDs.isEmpty)
            .padding(.horizontal, .s16)
            .padding(.bottom, .s8)
        }
        .background(.bgWt)
        .presentationDetents([.fraction(0.8), .large])
        .presentationCornerRadius(24)
        .task {
            await self.load()
        }
    }

    /// 한 줄.
    private func row(_ item: SharedSpending) -> some View {
        let isSelected = self.selectedIDs.contains(item.id)
        return Button {
            if isSelected {
                self.selectedIDs.removeAll { $0 == item.id }
            } else {
                self.selectedIDs.append(item.id)
            }
        } label: {
            HStack(spacing: .s12) {
                IconView(CategoryIcon(iconKey: item.iconKey), size: .s24)
                    .frame(width: 40, height: 40)
                    .background(.bgSecondary, in: .circle)
                Text(item.content)
                    .typography(.body3)
                    .foregroundStyle(.textIconPrimaryBk)
                    .lineLimit(1)
                Spacer(minLength: 8)
                Text("-\(item.amount.formatted())원")
                    .typography(.body3, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)
                Group {
                    if isSelected {
                        IconView(.checkCircleFill, size: .s24)
                            .foregroundStyle(.brand500)
                    } else {
                        Circle()
                            .stroke(Color.borderDefault, lineWidth: 1.5)
                            .frame(width: 22, height: 22)
                    }
                }
                .frame(width: 24, height: 24)
            }
            .padding(.vertical, .s6)
            .contentShape(.rect)
        }
        .buttonStyle(.dsPress)
    }

    /// 가계부 저장소에서 이번 달 지출을 읽어 날짜별로 묶는다.
    private func load() async {
        let calendar = Calendar.current
        let now = Date()
        guard let month = calendar.dateInterval(of: .month, for: now),
              let categories = try? await self.environment.categoryRepository.fetchCategories(),
              let transactions = try? await self.environment.transactionRepository.fetchTransactions(in: month)
        else { return }

        let expenseCategories = Dictionary(
            uniqueKeysWithValues: categories.filter { $0.type == .expense }.map { ($0.id, $0) }
        )
        let items = transactions
            .filter { expenseCategories[$0.categoryID] != nil }
            .sorted { $0.date > $1.date }
            .map {
                SharedSpending(
                    id: $0.id,
                    content: $0.content,
                    amount: $0.amount,
                    date: $0.date,
                    iconKey: expenseCategories[$0.categoryID]?.iconKey
                )
            }
        let grouped = Dictionary(grouping: items) { calendar.startOfDay(for: $0.date) }
        self.sections = grouped.keys.sorted(by: >).map { (day: $0, items: grouped[$0] ?? []) }
    }
}
