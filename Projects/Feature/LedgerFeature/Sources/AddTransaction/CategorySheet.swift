import SwiftUI

import DesignSystem
import TransactionDomain

// MARK: - CategorySheet

/// 내역추가의 카테고리 바텀시트. 지출과 수입을 토글로 바꿔 가며 고르고, 버튼을 누를 때만 결과를 넘긴다.
struct CategorySheet: View {

    /// 고를 수 있는 카테고리 전체. 지출용과 수입용이 섞여 있다.
    let categories: [TransactionCategory]

    /// "다음으로"나 "변경하기"를 눌렀을 때 고른 카테고리를 받는다.
    let onSelect: (TransactionCategory) -> Void

    /// 금액 단계에서 연 "카테고리 변경" 시트인지. 열 때 정하고 닫힐 때까지 바꾸지 않는다.
    @State private var isChangeMode: Bool

    /// 토글로 보고 있는 종류.
    @State private var type: TransactionType

    /// 고른 카테고리. 버튼을 누르기 전까지는 시트 안에서만 바뀐다.
    @State private var selection: TransactionCategory.ID?

    /// 시트를 닫는다.
    @Environment(\.dismiss) private var dismiss

    /// 입력 줄의 카테고리를 처음 값으로 시트를 만든다. 고른 게 없으면 지출부터 보인다.
    init(
        categories: [TransactionCategory],
        selectedCategory: TransactionCategory?,
        isChangeMode: Bool,
        onSelect: @escaping (TransactionCategory) -> Void
    ) {
        self.categories = categories
        self.onSelect = onSelect
        self._isChangeMode = State(initialValue: isChangeMode)
        self._type = State(initialValue: selectedCategory?.type ?? .expense)
        self._selection = State(initialValue: selectedCategory?.id)
    }

    var body: some View {
        VStack(spacing: .s24) {
            self.titleRow

            SegmentedControl(selection: self.$type, options: [.expense, .income], size: .large) { type in
                switch type {
                case .expense: "지출"
                case .income: "수입"
                }
            }

            self.grid

            Button(self.isChangeMode ? "변경하기" : "다음으로") {
                guard let selected = self.selectedCategory else {
                    return
                }

                self.onSelect(selected)
                self.dismiss()
            }
            .buttonStyle(.ds(.primary))
            .disabled(self.selectedCategory == nil)
        }
        .padding(.horizontal, .s16)
        .padding(.top, .s24)
        .padding(.bottom, .s8)
    }

    /// 제목과 닫기 버튼.
    private var titleRow: some View {
        HStack {
            Text(self.isChangeMode ? "카테고리 변경" : "카테고리 선택")
                .typography(.body2, weight: .semibold)
                .foregroundStyle(.textIconPrimaryBk)

            Spacer()

            IconButton(.close, size: .small, accessibilityLabel: "닫기") {
                self.dismiss()
            }
        }
    }

    /// 고른 카테고리. 다른 종류로 토글을 바꿔도 고른 것은 남는다.
    private var selectedCategory: TransactionCategory? {
        self.categories.first { $0.id == self.selection }
    }

    /// 보고 있는 종류의 카테고리 4열 그리드.
    private var grid: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: Space.s8.rawValue), count: 4),
            spacing: Space.s16.rawValue
        ) {
            ForEach(self.categories.filter { $0.type == self.type }) { category in
                self.cell(category)
            }
        }
    }

    /// 카테고리 하나. 고른 칸은 연초록 원과 초록 글자다.
    private func cell(_ category: TransactionCategory) -> some View {
        let isSelected = category.id == self.selection

        return Button {
            self.selection = category.id
        } label: {
            VStack(spacing: .s8) {
                IconView(CategoryIcon(iconKey: category.iconKey), size: .s24)
                    .frame(width: Layout.iconBubbleSize, height: Layout.iconBubbleSize)
                    .background(Circle().fill(isSelected ? Color.brand100 : .bgPrimary))
                    .overlay {
                        if isSelected {
                            Circle().strokeBorder(.brand500, lineWidth: Layout.selectionLineWidth)
                        }
                    }

                Text(category.name)
                    .typography(.caption1, weight: isSelected ? .semibold : .medium)
                    .foregroundStyle(isSelected ? .brand700 : .textIconPrimaryBk)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Layout

/// 카테고리 시트의 값. 피그마 노드를 열지 못해 홈 내역 줄의 아이콘 원 크기를 따랐다.
private enum Layout {

    static let iconBubbleSize: CGFloat = 48
    static let selectionLineWidth: CGFloat = 1.5
}
