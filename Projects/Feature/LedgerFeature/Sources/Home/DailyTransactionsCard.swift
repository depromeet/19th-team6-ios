import Foundation
import SwiftUI

import DesignSystem
import FeatureUtils
import TransactionDomain

// MARK: - DailyTransactionsCard

/// 선택 날짜와 그날 지출 합계, 내역 목록. 수입은 절취선 아래 따로 구역을 두고 합계에는 더하지 않는다.
/// 수입만 있는 날은 지출 목록 구역 없이 합계 바로 아래에 수입 구역이 온다.
struct DailyTransactionsCard: View {

    /// 선택 날짜. 카드 제목으로 보여 준다.
    let date: Date

    /// 그날 내역을 어디까지 불러왔는지와 불러온 내역. `loaded`가 아니면 합계와 목록 대신 안내 문구를 보여 준다.
    let loadState: LoadState<(expenses: [TransactionDomain.Transaction], incomes: [TransactionDomain.Transaction])>

    /// 내역을 불러오지 못했을 때 "다시 시도"를 누르면 부른다.
    let onRetry: () -> Void

    var body: some View {
        ReceiptCard {
            self.head

            switch self.loadState {
            case .loading:
                LoadingNotice()
            case .failed:
                LoadFailureNotice(message: "내역을 불러오지 못했어요", onRetry: self.onRetry)
            case let .loaded((expenses, incomes)):
                if expenses.isEmpty, incomes.isEmpty {
                    self.emptyState
                }

                if !expenses.isEmpty {
                    self.rows(expenses)
                }

                if !incomes.isEmpty {
                    self.rows(incomes)
                }
            }
        }
    }

    /// 머리 오른쪽의 지출 합계. 아직 모르는 합계가 0원으로 보이지 않게, 불러오기 전이면 `nil`이다.
    private var totalExpenseText: String? {
        guard case let .loaded((expenses, _)) = self.loadState else {
            return nil
        }

        let totalExpense = expenses.reduce(0) { $0 + $1.amount }

        return "\(AmountFormat.expense(totalExpense))원"
    }

    /// 카드 맨 위의 선택 날짜와 지출 합계.
    private var head: some View {
        HStack {
            Text(LedgerDateFormat.day(self.date))
                .typography(.body3, weight: .medium)

            Spacer()

            if let totalExpenseText = self.totalExpenseText {
                Text(totalExpenseText)
                    .typography(.body2, weight: .semibold)
            }
        }
        .foregroundStyle(.textIconPrimaryBk)
        .padding(.horizontal, .s16)
        .padding(.top, .s16)
        .padding(.bottom, .s4)
    }

    /// 내역이 없을 때 안내.
    private var emptyState: some View {
        VStack(spacing: .s4) {
            // TODO: 귀여운 뭉치 에셋이 나오면 안내 문구 위에 넣기!
            Text("첫 내역을 남겨볼까요?")
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)

            Text("오른쪽 아래 + 버튼으로 기록할 수 있어요")
                .typography(.caption1)
                .foregroundStyle(.textIconTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, .s32)
    }

    /// 내역 줄들.
    private func rows(_ items: [TransactionDomain.Transaction]) -> some View {
        VStack(spacing: .s20) {
            ForEach(items) { item in
                TransactionRow(item: item)
            }
        }
        .padding(.s16)
    }
}

// MARK: - TransactionRow

/// 내역 한 줄. 카테고리 아이콘, 내용과 카테고리 이름, 금액.
private struct TransactionRow: View {

    /// 그릴 내역. SwiftUI에도 `Transaction`이 있어 모듈 이름을 붙인다.
    let item: TransactionDomain.Transaction

    var body: some View {
        HStack(spacing: .s12) {
            IconView(CategoryIcon(iconKey: self.item.category.iconKey), size: .s24)
                .frame(width: Layout.iconBubbleSize, height: Layout.iconBubbleSize)
                .background(Circle().fill(.bgPrimary))

            VStack(alignment: .leading, spacing: 0) {
                Text(self.item.content)
                    .typography(.body3, weight: .medium)
                    .foregroundStyle(.textIconPrimaryBk)

                Text(self.item.category.name)
                    .typography(.caption2, weight: .medium)
                    .foregroundStyle(.textIconTertiary)
            }
            .lineLimit(1)

            Spacer()

            HStack(spacing: .s4) {
                Text("\(self.item.category.type.amountSign)\(AmountFormat.number(self.item.amount))원")
                    .typography(.body3, weight: .semibold)
                    .foregroundStyle(self.item.category.type.amountColor)

                IconView(.chevronRight, size: .s16)
                    .foregroundStyle(.textIconTertiary)
            }
        }
    }
}

// MARK: - Layout

/// 일일 내역 카드의 Figma 값.
private enum Layout {

    static let iconBubbleSize: CGFloat = 40
}
