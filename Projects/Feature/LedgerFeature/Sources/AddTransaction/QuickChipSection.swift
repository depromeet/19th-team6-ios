import SwiftUI

import DesignSystem
import FeatureUtils
import TransactionDomain

// MARK: - QuickChipSection

/// 내역추가 영수증의 맨 아래 구역. 제목 아래에 칩 목록이나 안내를 놓는다. 즐겨찾기와 이전 내역이 같이 쓴다.
struct QuickChipSection<Content: View>: View {

    /// 구역 제목. 예: "즐겨찾기".
    let title: String

    /// 제목 옆의 개수. 예: "10/14". 보여 주지 않으면 `nil`이다.
    var count: String?

    /// 제목 아래에 놓을 칩 목록이나 안내.
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: .s20) {
            HStack(spacing: .s4) {
                Text(self.title)
                    .typography(.caption1, weight: .semibold)
                    .foregroundStyle(.textIconSecondary)

                if let count = self.count {
                    Text(count)
                        .typography(.caption1, weight: .medium)
                        .foregroundStyle(.textIconTertiary)
                }
            }

            self.content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, .s20)
        .padding(.top, .s16)
        .padding(.bottom, .s8)
    }
}

// MARK: - QuickChip

/// 누르면 내역 한 줄이 쌓이는 칩. 카테고리 아이콘, 내용, 금액을 보여 준다.
struct QuickChip: View {

    /// 내역의 카테고리. 아이콘과 금액의 부호를 정한다.
    let category: TransactionCategory

    /// 내역의 내용. 한 줄에 다 안 들어가면 줄인다.
    let content: String

    /// 금액(원).
    let amount: Int

    /// 칩을 눌렀을 때 할 일.
    let action: () -> Void

    /// 금액 글자. 지출은 부호 없이, 수입은 `+`를 붙인다. 예: 지출 `5,500`, 수입 `+300,000`.
    private var amountText: String {
        switch self.category.type {
        case .expense: AmountFormat.number(self.amount)
        case .income: "\(self.category.type.amountSign)\(AmountFormat.number(self.amount))"
        }
    }

    var body: some View {
        Button(action: self.action) {
            HStack(spacing: .s6) {
                CategoryIconBubble(CategoryIcon(iconKey: self.category.iconKey), size: .small)

                Text(self.content)
                    .typography(.caption1, weight: .semibold)
                    .foregroundStyle(.textIconPrimaryBk)

                Text(self.amountText)
                    .typography(.caption1, weight: .medium)
                    .foregroundStyle(.textIconSecondary)
                    .fixedSize()
            }
            .lineLimit(1)
            .padding(.vertical, .s4)
            .padding(.leading, .s4)
            .padding(.trailing, .s16)
            .background(.bgPrimary, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(.dsPlain)
        .accessibilityHint("내역에 추가")
    }
}
