import SwiftUI

import DesignSystem
import FeatureUtils
import TransactionDomain

// MARK: - CategorySheet

/// 내역추가의 카테고리 바텀시트. 지출과 수입을 토글로 바꿔 가며 고르고, 버튼을 누를 때만 결과를 넘긴다.
struct CategorySheet: View {

    /// 고를 수 있는 카테고리를 어디까지 불러왔는지. `loaded`가 아니면 그리드 대신 안내를 보여 준다.
    let loadState: LoadState<[TransactionCategory]>?

    /// 카테고리를 불러오지 못했을 때 "다시 시도"를 누르면 부른다.
    let onRetry: () -> Void

    /// "다음으로"나 "변경하기"를 눌렀을 때 고른 카테고리를 받는다.
    let onSelect: (TransactionCategory) -> Void

    /// 금액 단계에서 연 "카테고리 변경" 시트인지.
    let isChangeMode: Bool

    /// 토글로 보고 있는 종류.
    @State private var type: TransactionType

    /// 고른 카테고리. 버튼을 누르기 전까지는 시트 안에서만 바뀐다.
    @State private var selection: TransactionCategory?

    /// 시트를 닫는다.
    @Environment(\.dismiss) private var dismiss

    /// 입력 줄의 카테고리를 처음 값으로 시트를 만든다. 고른 게 없으면 지출부터 보인다.
    init(
        loadState: LoadState<[TransactionCategory]>?,
        selectedCategory: TransactionCategory?,
        isChangeMode: Bool,
        onRetry: @escaping () -> Void,
        onSelect: @escaping (TransactionCategory) -> Void
    ) {
        self.loadState = loadState
        self.onRetry = onRetry
        self.onSelect = onSelect
        self.isChangeMode = isChangeMode
        self._type = State(initialValue: selectedCategory?.type ?? .expense)
        self._selection = State(initialValue: selectedCategory)
    }

    // TODO: CategoryFeature에 카테고리 선택 시트가 생기면 이 시트를 지우고 그걸로 바꾸기. "추가" 칸도 거기서 넣는다

    var body: some View {
        LedgerSheet(title: self.isChangeMode ? "카테고리 변경" : "카테고리 선택") {
            SegmentedControl(selection: self.$type, options: [.expense, .income], size: .large) { type in
                switch type {
                case .expense: "지출"
                case .income: "수입"
                }
            }

            switch self.loadState {
            case .loading, nil:
                LoadingNotice()
            case .failed:
                LoadFailureNotice(message: "카테고리를 불러오지 못했어요", onRetry: self.onRetry)
            case let .loaded(categories):
                self.grid(categories.filter { $0.type == self.type })
            }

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
    }

    /// 보고 있는 종류에서 고른 카테고리. 다른 종류로 토글하면 `nil`이고, 되돌아오면 고른 것이 다시 나온다.
    private var selectedCategory: TransactionCategory? {
        self.selection?.type == self.type ? self.selection : nil
    }

    /// 카테고리 4열 그리드.
    private func grid(_ categories: [TransactionCategory]) -> some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: Space.s8.rawValue), count: 4),
            spacing: Space.s16.rawValue
        ) {
            ForEach(categories) { category in
                self.cell(category)
            }
        }
    }

    /// 카테고리 하나. 고른 칸은 연초록 원과 초록 글자다.
    private func cell(_ category: TransactionCategory) -> some View {
        let isSelected = category == self.selection

        return Button {
            self.selection = category
        } label: {
            VStack(spacing: .s8) {
                IconView(CategoryIcon(iconKey: category.iconKey), size: .s32)
                    .frame(width: Layout.iconBubbleSize, height: Layout.iconBubbleSize)
                    .background(Circle().fill(isSelected ? Color.brand100 : .bgPrimary))
                    .overlay {
                        if isSelected {
                            Circle().strokeBorder(.brand500, lineWidth: Layout.selectionLineWidth)
                        }
                    }

                Text(category.name)
                    .typography(.caption1, weight: isSelected ? .semibold : .medium)
                    .foregroundStyle(isSelected ? .brand700 : .textIconSecondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.dsPlain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Layout

/// 카테고리 시트의 Figma 값.
private enum Layout {

    static let iconBubbleSize: CGFloat = 56
    static let selectionLineWidth: CGFloat = 1.5
}
