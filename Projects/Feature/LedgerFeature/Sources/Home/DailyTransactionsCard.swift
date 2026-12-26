import SwiftUI

import DesignSystem
import FeatureUtils
import TransactionDomain

// MARK: - DailyTransactionsCard

/// 선택 날짜의 지출 합계와 내역 목록. 수입은 절취선 아래 따로 구역을 두고 합계에는 더하지 않는다.
/// 수입만 있는 날은 지출 목록 구역 없이 합계 바로 아래에 수입 구역이 온다.
struct DailyTransactionsCard: View {

    /// 그날 내역을 어디까지 불러왔는지와 불러온 내역. `loaded`가 아니면 합계와 목록 대신 안내 문구를 보여 준다.
    let loadState: TransactionsLoadState

    /// 내역을 불러오지 못했을 때 "다시 시도"를 누르면 부른다.
    let onRetry: () -> Void

    var body: some View {
        ReceiptCard {
            self.head(title: "일일 지출 내역", amount: self.totalExpenseText)

            switch self.loadState {
            case .loading:
                self.loadingState
            case .failed:
                self.failureState
            case let .loaded(expenses, incomes):
                if expenses.isEmpty, incomes.isEmpty {
                    self.emptyState
                }

                if !expenses.isEmpty {
                    self.rows(expenses)
                }

                if !incomes.isEmpty {
                    VStack(spacing: 0) {
                        self.head(title: "수입", amount: nil)
                        self.rows(incomes)
                    }
                }
            }
        }
    }

    /// 머리 오른쪽의 지출 합계. 아직 모르는 합계가 0원으로 보이지 않게, 불러오기 전이면 `nil`이다.
    private var totalExpenseText: String? {
        guard case let .loaded(expenses, _) = self.loadState else {
            return nil
        }

        let totalExpense = expenses.reduce(0) { $0 + $1.amount }

        return "\(AmountFormat.expense(totalExpense))원"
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

    // TODO: 내역 카드의 로딩과 실패 디자인이 나오면 loadingState와 failureState 교체하기

    /// 그 달을 처음 불러오는 동안의 안내.
    private var loadingState: some View {
        Text("불러오는 중이에요")
            .typography(.body3, weight: .medium)
            .foregroundStyle(.textIconTertiary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, .s32)
    }

    /// 불러오지 못했을 때의 안내와 다시 시도 버튼.
    private var failureState: some View {
        VStack(spacing: .s4) {
            Text("내역을 불러오지 못했어요")
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)

            Button("다시 시도", action: self.onRetry)
                .buttonStyle(.dsText(.medium))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, .s32)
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
        VStack(spacing: .s12) {
            ForEach(items) { item in
                TransactionRow(item: item)
            }
        }
        .padding(.horizontal, .s16)
        .padding(.vertical, .s8)
    }
}

// MARK: - TransactionRow

/// 내역 한 줄. 카테고리 아이콘, 내용, 금액.
private struct TransactionRow: View {

    /// 그릴 내역. SwiftUI에도 `Transaction`이 있어 모듈 이름을 붙인다.
    let item: TransactionDomain.Transaction

    var body: some View {
        HStack(spacing: .s12) {
            IconView(CategoryIcon(iconKey: self.item.category.iconKey), size: .s24)
                .frame(width: Layout.iconBubbleSize, height: Layout.iconBubbleSize)
                .background(RoundedRectangle(cornerRadius: .r12).fill(.bgPrimary))

            Text(self.item.content)
                .typography(.body3, weight: .medium)
                .foregroundStyle(.textIconPrimaryBk)
                .lineLimit(1)

            Spacer()

            Text(self.amountText)
                .typography(.body3, weight: .semibold)
                .foregroundStyle(self.item.category.type == .income ? .brand600 : .textIconPrimaryBk)

            IconView(.chevronRight, size: .s16)
                .foregroundStyle(.textIconTertiary)
        }
    }

    /// 지출은 `-4,000원`, 수입은 `+2,500,000원`.
    private var amountText: String {
        let number = AmountFormat.number(self.item.amount)

        switch self.item.category.type {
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
