import SwiftUI

import DesignSystem
import FeatureUtils
import TransactionDomain

// MARK: - DailyTransactionsCard

/// 선택 날짜의 지출 합계와 내역 목록. 수입은 절취선 아래 따로 구역을 두고 합계에는 더하지 않는다.
struct DailyTransactionsCard: View {

    /// 그날의 지출 내역.
    let expenses: [CategorizedTransaction]

    /// 그날의 수입 내역.
    let incomes: [CategorizedTransaction]

    /// 그날 지출 합계(원).
    let totalExpense: Int

    /// '방금' 표시를 붙일 내역. 목록 맨 위로 올린다.
    var justAddedIDs: Set<TransactionDomain.Transaction.ID> = []

    var body: some View {
        ReceiptCard {
            self.head(title: "일일 지출 내역", amount: "\(AmountFormat.expense(self.totalExpense))원")

            if self.expenses.isEmpty, self.incomes.isEmpty {
                self.emptyState
            } else {
                self.rows(self.expenses)
            }

            if !self.incomes.isEmpty {
                VStack(spacing: 0) {
                    self.head(title: "수입", amount: nil)
                    self.rows(self.incomes)
                }
            }
        }
    }

    /// 구역 제목 줄. `amount`가 있으면 오른쪽에 붙인다.
    private func head(title: String, amount: String?) -> some View {
        HStack {
            Text(title)
                .typography(.body3, weight: .semibold)

            Spacer()

            if let amount {
                Text(amount)
                    .typography(.body3, weight: .semibold)
            }
        }
        .foregroundStyle(.textIconPrimaryBk)
        .padding(.horizontal, .s16)
        .padding(.top, .s16)
        .padding(.bottom, .s8)
    }

    /// 내역이 없을 때 안내.
    private var emptyState: some View {
        VStack(spacing: .s4) {
            // TODO: 귀여운 뭉치 에셋이 나오면 안내 문구 위에 넣기!
            Text("오늘 첫 내역을 남겨볼까요?")
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)

            Text("오른쪽 아래 + 버튼으로 기록할 수 있어요")
                .typography(.caption1)
                .foregroundStyle(.textIconTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, .s32)
    }

    /// 방금 기록한 내역을 앞으로 올린다. 나머지 순서는 그대로 둔다.
    private func sortedByJustAdded(_ items: [CategorizedTransaction]) -> [CategorizedTransaction] {
        items.filter { self.justAddedIDs.contains($0.id) } + items.filter { !self.justAddedIDs.contains($0.id) }
    }

    /// 내역 줄들.
    private func rows(_ items: [CategorizedTransaction]) -> some View {
        VStack(spacing: .s12) {
            ForEach(self.sortedByJustAdded(items)) { item in
                TransactionRow(item: item, isJustAdded: self.justAddedIDs.contains(item.id))
            }
        }
        .animation(.easeOut(duration: 0.3), value: self.justAddedIDs)
        .padding(.horizontal, .s16)
        .padding(.vertical, .s8)
    }
}

// MARK: - TransactionRow

/// 내역 한 줄. 카테고리 아이콘, 내용, 금액.
private struct TransactionRow: View {

    /// 그릴 내역.
    let item: CategorizedTransaction

    /// 방금 기록한 내역인지.
    var isJustAdded = false

    var body: some View {
        HStack(spacing: .s12) {
            IconView(CategoryIcon(iconKey: self.item.category?.iconKey), size: .s24)
                .frame(width: Layout.iconBubbleSize, height: Layout.iconBubbleSize)
                .background(RoundedRectangle(cornerRadius: .r12).fill(.bgPrimary))

            Text(self.item.transaction.content)
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)
                .lineLimit(1)

            if self.isJustAdded {
                Text("방금")
                    .typography(.caption2, weight: .semibold)
                    .foregroundStyle(.brand600)
                    .transition(.opacity)
            }

            Spacer()

            Text(self.amountText)
                .typography(.body3, weight: .semibold)
                .foregroundStyle(self.item.type == .income ? .brand600 : .textIconPrimaryBk)

            IconView(.chevronRight, size: .s16)
                .foregroundStyle(.textIconTertiary)
        }
    }

    /// 지출은 `-4,000원`, 수입은 `+2,500,000원`.
    private var amountText: String {
        let number = AmountFormat.number(self.item.transaction.amount)

        switch self.item.type {
        case .expense: return "-\(number)원"
        case .income: return "+\(number)원"
        }
    }
}

// MARK: - Layout

/// 일일 내역 카드의 Figma 값.
private enum Layout {

    static let iconBubbleSize: CGFloat = 40
}
